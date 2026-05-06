import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'auth_provider.dart';

class Category {
  final int id;
  final String name;
  final String emoji;

  Category({
    required this.id,
    required this.name,
    required this.emoji,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.parse(json['id'].toString()),
      name: json['name'],
      emoji: json['emoji'],
    );
  }
}

class Product {
  final int id;
  final String name;
  final double price;
  final String emoji;
  final String description;
  final String categoryName;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
    required this.description,
    required this.categoryName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.parse(json['id'].toString()),
      name: json['name'],
      price: double.parse(json['price'].toString()),
      emoji: json['emoji'],
      description: json['description'] ?? '',
      categoryName: json['category_name'] ?? '',
    );
  }
}

class ProductProvider extends ChangeNotifier {
  List<Category> _categories = [];
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  int _selectedCategory = 0; // 0 = All
  bool _loading = false;
  String _searchQuery = '';

  List<Category> get categories => _categories;
  List<Product> get products => _filteredProducts;
  int get selectedCategory => _selectedCategory;
  bool get loading => _loading;
  String get searchQuery => _searchQuery;

  // ── Categories Fetch ──────────────────────
  Future<void> fetchCategories() async {
    try {
      final res = await http.get(
        Uri.parse('${AuthProvider.baseUrl}/get_categories.php'),
      );
      final data = jsonDecode(res.body);
      if (data['success']) {
        _categories = (data['categories'] as List)
            .map((c) => Category.fromJson(c))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Categories Error: $e');
    }
  }

  // ── Products Fetch ────────────────────────
  Future<void> fetchProducts({int categoryId = 0, String search = ''}) async {
    _loading = true;
    notifyListeners();

    try {
      final res = await http.post(
        Uri.parse('${AuthProvider.baseUrl}/get_products.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'category_id': categoryId,
          'search': search,
        }),
      );
      final data = jsonDecode(res.body);
      if (data['success']) {
        _products =
            (data['products'] as List).map((p) => Product.fromJson(p)).toList();
        _filteredProducts = _products;
      }
    } catch (e) {
      print('Products Error: $e');
    }

    _loading = false;
    notifyListeners();
  }

  // ── Category Select ───────────────────────
  void selectCategory(int categoryId) {
    _selectedCategory = categoryId;
    _searchQuery = '';
    fetchProducts(categoryId: categoryId);
    notifyListeners();
  }

  // ── Search ────────────────────────────────
  void search(String query) {
    _searchQuery = query;
    _selectedCategory = 0;
    fetchProducts(search: query);
    notifyListeners();
  }

  // ── Reset ─────────────────────────────────
  void reset() {
    _selectedCategory = 0;
    _searchQuery = '';
    fetchProducts();
  }
}
