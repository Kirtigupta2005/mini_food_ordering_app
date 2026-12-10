import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../provider/auth_provider.dart';
import '../provider/cart_provider.dart';
import '../service/api_service.dart';
import '../service/notification_service.dart';
import '../utils/app_colors.dart';
import '../utils/show_message.dart';
import '../utils/validators.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final mobile = TextEditingController();
  final address = TextEditingController();
  final pincode = TextEditingController();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    name.text = auth.name;
    mobile.text = auth.mobile;
  }

  void setLoading(bool value) {
    if (!mounted) return;
    setState(() {
      loading = value;
    });
  }

  void showError(String error) {
    setLoading(false);
    showMessage(error);
  }

  Future<Map<String, dynamic>> createOrder(String paymentMethod) {
    final cart = context.read<CartProvider>();

    final items = [];
    for (final item in cart.items) {
      items.add({'food_id': item.food.id, 'quantity': item.quantity});
    }

    return ApiService().post('/orders', {
      'items': items,
      'name': name.text.trim(),
      'mobile': mobile.text.trim(),
      'address': address.text.trim(),
      'pincode': pincode.text.trim(),
      'payment_method': paymentMethod,
      'device_id': deviceId,
    });
  }

  Future<void> cashOnDelivery() async {
    if (!formKey.currentState!.validate()) return;
    setLoading(true);

    final order = await createOrder('cash');
    if (order['error'] != null) {
      showError(order['error']);
      return;
    }
    showSuccess(order);
  }

  Future<void> payOnline() async {
    if (!formKey.currentState!.validate()) return;
    if (kIsWeb) {
      showMessage('Online payment works only on a phone');
      return;
    }
    setLoading(true);

    final order = await createOrder('online');
    if (order['error'] != null) {
      showError(order['error']);
      return;
    }

    final payment = await ApiService().post('/payment/create', {
      'id': order['id'],
    });
    if (payment['error'] != null) {
      showError(payment['error']);
      return;
    }

    final razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (
      PaymentSuccessResponse response,
    ) {
      razorpay.clear();
      verifyPayment(order['id'], response);
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (
      PaymentFailureResponse response,
    ) {
      razorpay.clear();
      showError('Payment failed');
    });
    razorpay.open({
      'key': payment['key'],
      'order_id': payment['razorpay_order_id'],
      'amount': payment['amount'],
      'name': 'Food Ordering App',
      'prefill': {'contact': '+91${mobile.text.trim()}'},
    });
  }

  Future<void> verifyPayment(int id, PaymentSuccessResponse response) async {
    final order = await ApiService().post('/payment/verify', {
      'id': id,
      'payment_id': response.paymentId,
      'signature': response.signature,
    });
    if (order['error'] != null) {
      showError(order['error']);
      return;
    }
    showSuccess(order);
  }

  void showSuccess(Map<String, dynamic> order) {
    if (!mounted) return;
    context.read<CartProvider>().clear();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.green, size: 60),
        title: const Text('Order Confirmed!'),
        content: Text(
          'Order #${order['order_id']} is confirmed.\n\n'
          'Payment: ${order['payment_status']}',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: name,
              validator: checkRequired,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: mobile,
              validator: checkMobile,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile number'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: address,
              validator: checkRequired,
              decoration: const InputDecoration(labelText: 'Delivery address'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: pincode,
              validator: checkPincode,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Pincode'),
            ),
            const SizedBox(height: 24),
            Text(
              'Order Total: ₹${cart.grandTotal.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: loading ? null : payOnline,
              child: Text(loading ? 'Please wait...' : 'Proceed to Payment'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: loading ? null : cashOnDelivery,
              child: const Text('Cash on delivery'),
            ),
          ],
        ),
      ),
    );
  }
}
