import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const String baseUrl = 'http://10.54.121.223/flutter_shop';

  Map<String, dynamic>? _user;
  bool get isLoggedIn => _user != null;
  Map<String, dynamic>? get user => _user;

  // Profile image full URL
  String get profileImageUrl {
    final img = _user?['profile_image'];
    if (img == null || img.toString().isEmpty) return '';
    return '$baseUrl/$img';
  }

  // ── SIGNUP with Image ─────────────────────
  Future<String> signup(
      String name,
      String email,
      String password,
      File? imageFile,
      ) async {
    try {
      // Multipart request — image + text dono bhejne ke liye
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/signup.php'),
      );

      // Text fields
      request.fields['name']     = name.trim();
      request.fields['email']    = email.trim();
      request.fields['password'] = password.trim();

      // Image file — agar select ki hai
      if (imageFile != null) {
        final ext = imageFile.path.split('.').last.toLowerCase();
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', ext),
        ));
      }

      final streamedRes = await request.send();
      final res         = await http.Response.fromStream(streamedRes);

      print('Signup Response: ${res.body}');

      final data = jsonDecode(res.body);
      return data['message'];
    } catch (e) {
      print('Signup Error: $e');
      return 'Error: $e';
    }
  }

  // ── LOGIN ─────────────────────────────────
  Future<String> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email'   : email.trim(),
          'password': password.trim(),
        }),
      );

      print('Login Response: ${res.body}');

      final data = jsonDecode(res.body);

      if (data['success']) {
        _user = data['user'];
        final prefs = await SharedPreferences.getInstance();
        prefs.setInt('user_id', int.parse(_user!['id'].toString()));
        notifyListeners();
      }

      return data['message'];
    } catch (e) {
      return 'Error: $e';
    }
  }

  // ── LOGOUT ────────────────────────────────
  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('user_id');
    notifyListeners();
  }
}