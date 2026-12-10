import 'package:material_ui/material_ui.dart';

import '../service/api_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int id;

  const OrderDetailsScreen(this.id, {super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Map<String, dynamic>? order;
  String message = 'Loading...';

  @override
  void initState() {
    super.initState();
    loadOrder();
  }

  Future<void> loadOrder() async {
    try {
      order = await ApiService().get('/orders/${widget.id}');
    } catch (e) {
      message = 'Could not load this order';
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: order == null ? Center(child: Text(message)) : buildDetails(order!),
    );
  }

  Widget buildDetails(Map<String, dynamic> order) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        buildRow('Order ID', order['order_id']),
        buildRow('Amount', '₹${order['amount'].toStringAsFixed(2)}'),
        buildRow('Payment Status', order['payment_status']),
        buildRow('Order Status', order['order_status']),
        buildRow('Payment ID', order['payment_id'] ?? '-'),
        buildRow('Name', order['name']),
        buildRow('Mobile', order['mobile']),
        buildRow('Address', '${order['address']} - ${order['pincode']}'),
        const Divider(),
        for (final item in order['items'])
          buildRow(
            '${item['quantity']} x ${item['food_name']}',
            '₹${item['price'] * item['quantity']}',
          ),
      ],
    );
  }

  Widget buildRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(title)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
