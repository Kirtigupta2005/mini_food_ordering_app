import 'package:flutter/foundation.dart';

import '../models/cart_model.dart';
import '../models/food_model.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> items = [];

  void add(FoodModel food) {
    for (final item in items) {
      if (item.food.id == food.id) {
        item.quantity++;
        notifyListeners();
        return;
      }
    }
    items.add(CartItem(food));
    notifyListeners();
  }

  void decrease(CartItem item) {
    item.quantity--;
    if (item.quantity == 0) {
      items.remove(item);
    }
    notifyListeners();
  }

  void remove(CartItem item) {
    items.remove(item);
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }

  int get subtotal {
    int total = 0;
    for (final item in items) {
      total += item.food.price * item.quantity;
    }
    return total;
  }

  int get deliveryFee {
    if (subtotal >= 499) {
      return 0;
    }
    return 40;
  }

  double get taxes {
    return subtotal * 0.05;
  }

  double get grandTotal {
    return subtotal + deliveryFee + taxes;
  }
}
