import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../service/api_service.dart';

class AuthProvider extends ChangeNotifier {
  String name = '';
  String email = '';
  String mobile = '';
  bool loading = true;

  AuthProvider() {
    loadSavedUser();
  }

  Future<void> loadSavedUser() async {
    final storage = await SharedPreferences.getInstance();
    name = storage.getString('name') ?? '';
    email = storage.getString('email') ?? '';
    mobile = storage.getString('mobile') ?? '';
    ApiService.token = storage.getString('token') ?? '';
    loading = false;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    final data = await ApiService().post('/login', {
      'email': email,
      'password': password,
    });
    return saveUser(data);
  }

  Future<String?> register(
    String name,
    String email,
    String mobile,
    String password,
  ) async {
    final data = await ApiService().post('/register', {
      'name': name,
      'email': email,
      'mobile': mobile,
      'password': password,
    });
    return saveUser(data);
  }

  Future<String?> saveUser(Map<String, dynamic> data) async {
    if (data['error'] != null) {
      return data['error'];
    }
    if (data['token'] == null) {
      return 'Old server is running. Please restart the server';
    }

    final storage = await SharedPreferences.getInstance();
    await storage.setString('name', data['name']);
    await storage.setString('email', data['email']);
    await storage.setString('mobile', data['mobile']);
    await storage.setString('token', data['token']);
    await loadSavedUser();
    return null;
  }

  Future<void> logout() async {
    final storage = await SharedPreferences.getInstance();
    await storage.clear();
    await loadSavedUser();
  }
}
