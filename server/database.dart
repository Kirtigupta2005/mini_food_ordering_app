import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

final db = sqlite3.open(Platform.script.resolve('food.db').toFilePath());

void createTables() {
  final schema = File.fromUri(Platform.script.resolve('schema.sql'));
  db.execute(schema.readAsStringSync());

  if (findUser('demo@food.app') == null) {
    addUser('Demo User', 'demo@food.app', '9999999999', 'demo123');
  }
}

Map<String, dynamic>? firstRow(String sql, List<Object?> values) {
  final rows = db.select(sql, values);
  if (rows.isEmpty) return null;
  return Map<String, dynamic>.from(rows.first);
}

String randomText() {
  final random = Random.secure();
  final numbers = List.generate(24, (index) => random.nextInt(256));
  return base64UrlEncode(numbers);
}

String hashPassword(String password, String salt) {
  List<int> bytes = utf8.encode(salt + password);
  for (int i = 0; i < 100000; i++) {
    bytes = sha256.convert(bytes).bytes;
  }
  return base64Encode(bytes);
}

Map<String, dynamic>? findUser(String email) {
  return firstRow('SELECT * FROM users WHERE email = ?', [email]);
}

Map<String, dynamic>? findUserByToken(String token) {
  return firstRow('SELECT * FROM users WHERE token = ?', [token]);
}

void addUser(String name, String email, String mobile, String password) {
  final salt = randomText();
  db.execute(
    'INSERT INTO users (name, email, mobile, salt, password_hash) '
    'VALUES (?, ?, ?, ?, ?)',
    [name, email, mobile, salt, hashPassword(password, salt)],
  );
}

bool isPasswordCorrect(Map<String, dynamic> user, String password) {
  return hashPassword(password, user['salt']) == user['password_hash'];
}

String createToken(int userId) {
  final token = randomText();
  db.execute('UPDATE users SET token = ? WHERE id = ?', [token, userId]);
  return token;
}

List<Map<String, dynamic>> getFoods() {
  final rows = db.select('SELECT * FROM foods');
  return rows.map((row) => Map<String, dynamic>.from(row)).toList();
}

Map<String, dynamic>? findFood(int id) {
  return firstRow('SELECT * FROM foods WHERE id = ?', [id]);
}

int addOrder({
  required int userId,
  required double amount,
  required Map<String, dynamic> body,
  required String paymentStatus,
  required String orderStatus,
}) {
  db.execute(
    'INSERT INTO orders (user_id, amount, name, mobile, address, pincode, '
    'device_id, payment_status, order_status) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [
      userId,
      amount,
      body['name'],
      body['mobile'],
      body['address'],
      body['pincode'],
      body['device_id'],
      paymentStatus,
      orderStatus,
    ],
  );
  return db.lastInsertRowId;
}

void addOrderItem(int orderId, Map<String, dynamic> food, int quantity) {
  db.execute(
    'INSERT INTO order_items (order_id, food_name, price, quantity) '
    'VALUES (?, ?, ?, ?)',
    [orderId, food['name'], food['price'], quantity],
  );
}

Map<String, dynamic>? findOrder(int id, int userId) {
  final order = firstRow('SELECT * FROM orders WHERE id = ? AND user_id = ?', [
    id,
    userId,
  ]);
  if (order == null) return null;

  final items = db.select('SELECT * FROM order_items WHERE order_id = ?', [id]);
  order['items'] = items.map((row) => Map<String, dynamic>.from(row)).toList();
  order['order_id'] = 'ORD${1000 + id}';
  return order;
}

List<Map<String, dynamic>> getOrders(int userId) {
  final rows = db.select(
    'SELECT id FROM orders WHERE user_id = ? ORDER BY id DESC',
    [userId],
  );
  return rows.map((row) => findOrder(row['id'], userId)!).toList();
}

void saveRazorpayOrderId(int id, String razorpayOrderId) {
  db.execute('UPDATE orders SET razorpay_order_id = ? WHERE id = ?', [
    razorpayOrderId,
    id,
  ]);
}

void markOrderPaid(int id, String paymentId) {
  db.execute(
    "UPDATE orders SET payment_id = ?, payment_status = 'Paid', "
    "order_status = 'Confirmed' WHERE id = ?",
    [paymentId, id],
  );
}
