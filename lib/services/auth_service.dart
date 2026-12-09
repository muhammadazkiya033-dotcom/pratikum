import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

class AuthService {

  // LOGIN
  static Future<void> login(
    String email,
    String password,
  ) async {

    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? 'Login gagal',
      );
    }

    // Mengambil JWT dari response Laravel.
    final jwt = data['token'] ?? data['access_token'];

    if (jwt == null || jwt.toString().isEmpty) {
      throw Exception(
        'Token tidak ditemukan pada response Laravel',
      );
    }

    ApiService.token = jwt.toString();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'token',
      jwt.toString(),
    );
  }

  // MEMERIKSA TOKEN
  static Future<bool> checkLogin() async {

    final prefs = await SharedPreferences.getInstance();

    final savedToken = prefs.getString('token');

    if (savedToken == null || savedToken.isEmpty) {
      return false;
    }

    ApiService.token = savedToken;

    return true;
  }

  // LOGOUT
  static Future<void> logout() async {

    try {
      await http.post(
        Uri.parse('${ApiService.baseUrl}/logout'),
        headers: ApiService.headers,
      );
    } finally {
      ApiService.token = null;

      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('token');
    }
  }
}