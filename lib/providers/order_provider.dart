import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'auth_provider.dart';

class OrderProvider extends ChangeNotifier {
  List<dynamic> _orders = [];
  bool _loading = false;

  List<dynamic> get orders => _orders;
  bool get loading => _loading;

  Future<void> fetchOrders(AuthProvider auth) async {
    _loading = true;
    notifyListeners();

    try {
      // Step 1 — Auto tracking update karo
      await http.get(
        Uri.parse('${AuthProvider.baseUrl}/auto_tracking.php'),
      );

      // Step 2 — Latest orders fetch karo
      final res = await http.post(
        Uri.parse('${AuthProvider.baseUrl}/get_orders.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': auth.user!['id']}),
      );

      final data = jsonDecode(res.body);
      if (data['success']) {
        _orders = data['orders'];
      }
    } catch (e) {
      print('Error: $e');
    }

    _loading = false;
    notifyListeners();
  }
}
