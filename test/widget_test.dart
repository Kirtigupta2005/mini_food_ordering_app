import 'package:flutter_test/flutter_test.dart';
import 'package:mini_food_ordering_app/main.dart';
import 'package:mini_food_ordering_app/models/food_model.dart';
import 'package:mini_food_ordering_app/provider/cart_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Login screen opens', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
  });

  test('Cart calculates the total', () {
    final cart = CartProvider();
    final pizza = FoodModel(
      id: 2,
      name: 'Veg Pizza',
      description: '',
      image: '',
      price: 249,
    );

    cart.add(pizza);
    cart.add(pizza);
    expect(cart.subtotal, 498);
    expect(cart.deliveryFee, 40);
    expect(cart.grandTotal, closeTo(562.90, 0.001));

    cart.decrease(cart.items.first);
    expect(cart.subtotal, 249);

    cart.remove(cart.items.first);
    expect(cart.items, isEmpty);
  });
}
