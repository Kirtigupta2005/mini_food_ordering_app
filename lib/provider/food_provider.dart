import 'package:flutter/foundation.dart';

import '../models/food_model.dart';
import '../service/api_service.dart';

class FoodProvider extends ChangeNotifier {
  List<FoodModel> foods = [];
  bool loading = true;

  FoodProvider() {
    loadFoods();
  }

  Future<void> loadFoods() async {
    loading = true;
    notifyListeners();

    foods = [];
    try {
      final data = await ApiService().get('/foods');
      for (final item in data) {
        final food = FoodModel(
          id: item['id'],
          name: item['name'],
          description: item['description'],
          image: item['image'],
          price: item['price'],
        );
        foods.add(food);
      }
    } catch (e) {
      foods = [];
    }

    loading = false;
    notifyListeners();
  }
}
