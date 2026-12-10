import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../provider/cart_provider.dart';
import '../provider/food_provider.dart';
import '../widgets/food_image.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${auth.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OrdersScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              cart.clear();
              auth.logout();
            },
          ),
        ],
      ),
      body: buildMenu(context),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.shopping_cart),
        label: Text('Cart  ₹${cart.subtotal}'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CartScreen()),
          );
        },
      ),
    );
  }

  Widget buildMenu(BuildContext context) {
    final foodProvider = context.watch<FoodProvider>();
    final cart = context.read<CartProvider>();

    if (foodProvider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (foodProvider.foods.isEmpty) {
      return Center(
        child: FilledButton(
          onPressed: foodProvider.loadFoods,
          child: const Text('Could not load menu. Try again'),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      itemCount: foodProvider.foods.length,
      itemBuilder: (context, index) {
        final food = foodProvider.foods[index];
        return Card(
          child: ListTile(
            leading: FoodImage(food.image),
            title: Text(food.name),
            subtitle: Text('${food.description}\n₹${food.price}'),
            trailing: FilledButton(
              onPressed: () => cart.add(food),
              child: const Text('Add to Cart'),
            ),
          ),
        );
      },
    );
  }
}
