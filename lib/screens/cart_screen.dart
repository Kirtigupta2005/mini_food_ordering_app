import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../provider/cart_provider.dart';
import '../widgets/food_image.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    if (cart.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Cart')),
        body: const Center(child: Text('Your cart is empty')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final item in cart.items)
            Card(
              child: ListTile(
                leading: FoodImage(item.food.image),
                title: Text(item.food.name),
                subtitle: Text('₹${item.food.price * item.quantity}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => cart.decrease(item),
                    ),
                    Text('${item.quantity}'),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => cart.add(item.food),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => cart.remove(item),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text('Subtotal: ₹${cart.subtotal}'),
          Text('Delivery fee: ₹${cart.deliveryFee}'),
          Text('Taxes (5%): ₹${cart.taxes.toStringAsFixed(2)}'),
          const Divider(),
          Text(
            'Total: ₹${cart.grandTotal.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          FilledButton(
            child: const Text('Checkout'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CheckoutScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
