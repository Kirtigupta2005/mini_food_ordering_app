import 'dart:convert';
import 'dart:io';

import 'database.dart';
import 'email.dart';
import 'notification.dart';
import 'razorpay.dart';

Future<void> main() async {
  createTables();
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8080);
  stdout.writeln('Server running at http://localhost:8080');

  await for (final request in server) {
    try {
      await handle(request);
    } catch (error) {
      stdout.writeln('Error in ${request.uri.path}: $error');
      reply(request, 400, {'error': 'Bad request'});
    }
  }
}

Future<void> handle(HttpRequest request) async {
  final path = request.uri.path;
  final route = '${request.method} $path';

  if (request.method == 'OPTIONS') return reply(request, 200, {});

  if (route == 'GET /foods') return reply(request, 200, getFoods());
  if (path.startsWith('/images/')) return sendImage(request);
  if (route == 'POST /register') return register(request);
  if (route == 'POST /login') return login(request);

  final token = request.headers.value('Authorization') ?? '';
  final user = findUserByToken(token);
  if (user == null) {
    return reply(request, 401, {'error': 'Please log in again'});
  }

  if (route == 'POST /orders') return placeOrder(request, user);
  if (route == 'POST /payment/create') return createPayment(request, user);
  if (route == 'POST /payment/verify') return verifyPayment(request, user);
  if (route == 'GET /orders') {
    return reply(request, 200, getOrders(user['id']));
  }
  if (route.startsWith('GET /orders/')) {
    final id = int.tryParse(path.split('/').last) ?? 0;
    final order = findOrder(id, user['id']);
    if (order == null) return reply(request, 404, {'error': 'Order not found'});
    return reply(request, 200, order);
  }

  reply(request, 404, {'error': 'Not found'});
}

Future<void> register(HttpRequest request) async {
  final body = await readBody(request);
  final String name = body['name'];
  final String email = body['email'];
  final String mobile = body['mobile'];
  final String password = body['password'];

  if (name.isEmpty ||
      !email.contains('@') ||
      mobile.length != 10 ||
      password.length < 6) {
    return reply(request, 400, {'error': 'Please check your details'});
  }
  if (findUser(email) != null) {
    return reply(request, 409, {'error': 'This email is already registered'});
  }

  addUser(name, email, mobile, password);
  sendUser(request, 201, findUser(email)!);
}

Future<void> login(HttpRequest request) async {
  final body = await readBody(request);
  final user = findUser(body['email']);
  if (user == null || !isPasswordCorrect(user, body['password'])) {
    return reply(request, 401, {'error': 'Incorrect email or password'});
  }
  sendUser(request, 200, user);
}

void sendUser(HttpRequest request, int status, Map<String, dynamic> user) {
  reply(request, status, {
    'name': user['name'],
    'email': user['email'],
    'mobile': user['mobile'],
    'token': createToken(user['id']),
  });
}

Future<void> placeOrder(HttpRequest request, Map<String, dynamic> user) async {
  final body = await readBody(request);

  for (final field in ['name', 'mobile', 'address', 'pincode']) {
    if ((body[field] ?? '').isEmpty) {
      return reply(request, 400, {'error': 'Please enter $field'});
    }
  }

  final List items = body['items'];
  int subtotal = 0;
  for (final item in items) {
    final food = findFood(item['food_id']);
    if (food == null || item['quantity'] < 1) {
      return reply(request, 400, {'error': 'Invalid item'});
    }
    subtotal += (food['price'] * item['quantity']) as int;
  }
  if (items.isEmpty) return reply(request, 400, {'error': 'Cart is empty'});

  final deliveryFee = subtotal >= 499 ? 0 : 40;
  final amount = subtotal + deliveryFee + subtotal * 0.05;

  final isCash = body['payment_method'] == 'cash';
  final id = addOrder(
    userId: user['id'],
    amount: amount,
    body: body,
    paymentStatus: isCash ? 'Cash on delivery' : 'Pending',
    orderStatus: isCash ? 'Confirmed' : 'Pending',
  );
  for (final item in items) {
    addOrderItem(id, findFood(item['food_id'])!, item['quantity']);
  }

  final order = findOrder(id, user['id'])!;
  if (isCash) orderConfirmed(order, user);
  reply(request, 201, order);
}

Future<void> createPayment(
  HttpRequest request,
  Map<String, dynamic> user,
) async {
  final body = await readBody(request);
  final order = findOrder(body['id'], user['id']);
  if (order == null) return reply(request, 404, {'error': 'Order not found'});
  if (order['order_status'] == 'Confirmed') {
    return reply(request, 400, {'error': 'Order is already confirmed'});
  }

  final payment = await createRazorpayOrder(order['amount']);
  if (payment['error'] != null) return reply(request, 400, payment);

  saveRazorpayOrderId(order['id'], payment['razorpay_order_id']);
  reply(request, 200, payment);
}

Future<void> verifyPayment(
  HttpRequest request,
  Map<String, dynamic> user,
) async {
  final body = await readBody(request);
  final order = findOrder(body['id'], user['id']);
  if (order == null) return reply(request, 404, {'error': 'Order not found'});

  if (order['order_status'] == 'Confirmed') return reply(request, 200, order);

  final isReal = isSignatureCorrect(
    order['razorpay_order_id'] ?? '',
    body['payment_id'],
    body['signature'],
  );
  if (!isReal) return reply(request, 400, {'error': 'Payment not verified'});

  markOrderPaid(order['id'], body['payment_id']);
  final paidOrder = findOrder(order['id'], user['id'])!;
  orderConfirmed(paidOrder, user);
  reply(request, 200, paidOrder);
}

void orderConfirmed(Map<String, dynamic> order, Map<String, dynamic> user) {
  sendOrderEmail(order, user['email']);
  sendOrderNotification(order);
}

Future<Map<String, dynamic>> readBody(HttpRequest request) async {
  final text = await utf8.decodeStream(request);
  return jsonDecode(text);
}

Future<void> sendImage(HttpRequest request) async {
  final name = request.uri.pathSegments.last;
  final file = File.fromUri(Platform.script.resolve('images/$name'));
  if (!RegExp(r'^\d+\.jpg$').hasMatch(name) || !file.existsSync()) {
    return reply(request, 404, {'error': 'Image not found'});
  }
  final response = request.response;
  response.headers.contentType = ContentType('image', 'jpeg');
  response.headers.add('Access-Control-Allow-Origin', '*');
  response.add(file.readAsBytesSync());
  response.close();
}

void reply(HttpRequest request, int status, Object data) {
  final response = request.response;
  response.statusCode = status;
  response.headers.contentType = ContentType.json;
  response.headers.add('Access-Control-Allow-Origin', '*');
  response.headers.add('Access-Control-Allow-Methods', 'GET, POST');
  response.headers.add(
    'Access-Control-Allow-Headers',
    'Content-Type, Authorization',
  );
  response.write(jsonEncode(data));
  response.close();
}
