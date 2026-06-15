import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../models/region_model.dart';

class RegionService {
  Future<List<RegionModel>> getProvinces(String token) async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/provinces'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);
    return _parseRegions(data);
  }

  Future<List<RegionModel>> getRegencies(String token, int provinceId) async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/regencies?province_id=$provinceId'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);
    return _parseRegions(data);
  }

  Future<List<RegionModel>> getDistricts(String token, int regencyId) async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/districts?regency_id=$regencyId'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);
    return _parseRegions(data);
  }

  List<RegionModel> _parseRegions(dynamic raw) {
    List list = [];

    if (raw is List) {
      list = raw;
    } else if (raw is Map<String, dynamic>) {
      if (raw['data'] is List) {
        list = raw['data'];
      } else if (raw['data'] is Map<String, dynamic> && raw['data']['data'] is List) {
        list = raw['data']['data'];
      }
    }

    return list.map((e) => RegionModel.fromJson(e)).toList();
  }
}