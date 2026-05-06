import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'auth_provider.dart';

// ── Product / Cart model ───────────────────────────────────────────
class CartProduct {
  final int id;
  final String name;
  final double price;
  final String emoji;
  int qty;

  CartProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
    this.qty = 0,
  });

  CartProduct copyWith({int? qty}) {
    return CartProduct(
      id: id,
      name: name,
      price: price,
      emoji: emoji,
      qty: qty ?? this.qty,
    );
  }
}

// ── CartProvider ───────────────────────────────────────────────────
class CartProvider extends ChangeNotifier {
  final Map<int, CartProduct> _cart = {};
  bool _isProcessing = false;

  bool get isProcessing => _isProcessing;

  List<CartProduct> get cartItems =>
      _cart.values.where((p) => p.qty > 0).toList();

  double get total => cartItems.fold(0, (sum, p) => sum + p.price * p.qty);

  int get itemCount => cartItems.fold(0, (sum, p) => sum + p.qty);

  // ── Add product ──────────────────────────────────────────────────
  void add(CartProduct product) {
    if (product.id <= 0 || product.price < 0) {
      throw ArgumentError(
        'Invalid product: id must be positive, price must be non-negative',
      );
    }

    if (_cart.containsKey(product.id)) {
      _cart[product.id]!.qty++;
    } else {
      _cart[product.id] = CartProduct(
        id: product.id,
        name: product.name,
        price: product.price,
        emoji: product.emoji,
        qty: 1,
      );
    }
    notifyListeners();
  }

  // ── Remove one unit ──────────────────────────────────────────────
  void remove(int productId) {
    if (_cart.containsKey(productId)) {
      _cart[productId]!.qty--;
      if (_cart[productId]!.qty <= 0) {
        _cart.remove(productId);
      }
      notifyListeners();
    }
  }

  // ── Set quantity directly ────────────────────────────────────────
  void updateQuantity(int productId, int newQty) {
    if (newQty < 0) {
      throw ArgumentError('Quantity cannot be negative');
    }

    if (_cart.containsKey(productId)) {
      if (newQty == 0) {
        _cart.remove(productId);
      } else {
        _cart[productId]!.qty = newQty;
      }
      notifyListeners();
    }
  }

  // ── Clear cart ───────────────────────────────────────────────────
  void clear() {
    _cart.clear();
    notifyListeners();
  }

  // ── Place order after payment succeeds ───────────────────────────
  //
  // Works with both real Razorpay IDs and dummy test IDs.
  // Returns (success: bool, message: dynamic).
  Future<(bool, dynamic)> placeOrderAfterPayment(
      AuthProvider auth,
      String razorpayPaymentId,
      String razorpayOrderId,
      ) async {
    // ── Basic validation ─────────────────────────────────────────
    if (auth.user == null) {
      return (false, 'User not authenticated');
    }

    if (cartItems.isEmpty) {
      return (false, 'Cart is empty');
    }

    // Dummy IDs (from test mode) contain the word 'DUMMY' — allow them.
    // Real IDs must not be empty.
    final bool isDummy = razorpayPaymentId.contains('DUMMY');
    if (!isDummy && (razorpayPaymentId.isEmpty || razorpayOrderId.isEmpty)) {
      return (false, 'Invalid payment credentials');
    }

    _isProcessing = true;
    notifyListeners();

    try {
      final response = await http
          .post(
        Uri.parse('${AuthProvider.baseUrl}/place_order.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': auth.user!['id'],
          'total': total,
          'is_test': isDummy, // server can skip signature check in test mode
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_order_id': razorpayOrderId,
          'items': cartItems
              .map((p) => {
            'name': p.name,
            'qty': p.qty,
            'price': p.price,
          })
              .toList(),
        }),
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw TimeoutException(
          'Request timed out after 30 seconds',
        ),
      );

      // ── HTTP error ─────────────────────────────────────────────
      if (response.statusCode != 200) {
        return (false, 'Server error: ${response.statusCode}');
      }

      // ── Parse response ─────────────────────────────────────────
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (data['success'] == true) {
        clear(); // only clear cart on confirmed success
        return (true, data['message'] ?? 'Order placed successfully');
      } else {
        return (false, data['message'] ?? 'Failed to place order');
      }
    } on TimeoutException catch (e) {
      return (false, 'Network timeout: ${e.message}');
    } on FormatException catch (e) {
      return (false, 'Invalid response format: ${e.message}');
    } catch (e) {
      return (false, 'Error: ${e.toString()}');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}