import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppConfig.baseUrl}/login'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'username': username,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Login gagal',
        'errors': data['errors'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa backend dan koneksi Wi-Fi.',
      };
    }
  }

  Future<Map<String, dynamic>> me(String token) async {
    final response = await http
        .get(
          Uri.parse('${AppConfig.baseUrl}/me'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> profile(String token) async {
    final response = await http
        .get(
          Uri.parse('${AppConfig.baseUrl}/profile'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));

    return jsonDecode(response.body);
  }

  Future<void> logout(String token) async {
    await http.post(
      Uri.parse('${AppConfig.baseUrl}/logout'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }
}