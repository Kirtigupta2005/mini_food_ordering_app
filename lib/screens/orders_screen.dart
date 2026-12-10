import 'package:material_ui/material_ui.dart';

import '../service/api_service.dart';
import 'order_details_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List orders = [];
  String message = 'Loading...';

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      orders = await ApiService().get('/orders');
      message = 'No orders yet';
    } catch (e) {
      message = 'Could not load orders';
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? Center(child: Text(message))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  child: ListTile(
                    title: Text('Order #${order['order_id']}'),
                    subtitle: Text(
                      'Payment: ${order['payment_status']}\n'
                      'Order: ${order['order_status']}',
                    ),
                    trailing: Text('₹${order['amount'].toStringAsFixed(2)}'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderDetailsScreen(order['id']),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
