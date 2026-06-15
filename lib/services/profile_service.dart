import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../models/asset_history_model.dart';

class ProfileService {
  Future<List<AssetHistoryModel>> getHistories(String token) async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/profile/histories'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final raw = jsonDecode(response.body);

    List<dynamic> list = [];

    if (raw is List) {
      list = raw;
    } else if (raw is Map<String, dynamic>) {
      if (raw['data'] is List) {
        list = raw['data'];
      } else if (raw['data'] is Map<String, dynamic> &&
          raw['data']['data'] is List) {
        list = raw['data']['data'];
      }
    }

    return list
        .map((e) => AssetHistoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/change-password'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPasswordConfirmation,
      }),
    );

    return jsonDecode(response.body);
  }
}