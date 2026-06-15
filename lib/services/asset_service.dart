import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../core/config/app_config.dart';
import '../models/asset_detail_model.dart';
import '../models/asset_model.dart';
import '../models/paginated_asset_response.dart';

class AssetService {
  Future<PaginatedAssetResponse> getAssets(
    String token, {
    String? search,
    int? provinceId,
    int? regencyId,
    int? districtId,
    String? assetType,
    String? status,
    int page = 1,
    int perPage = 10,
  }) async {
    final query = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };

    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    if (provinceId != null) query['province_id'] = provinceId.toString();
    if (regencyId != null) query['regency_id'] = regencyId.toString();
    if (districtId != null) query['district_id'] = districtId.toString();

    if (assetType != null && assetType.trim().isNotEmpty) {
      query['asset_type'] = assetType.trim();
    }

    if (status != null && status.trim().isNotEmpty) {
      query['status'] = status.trim();
    }

    final uri = Uri.parse('${AppConfig.baseUrl}/assets')
        .replace(queryParameters: query);

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return PaginatedAssetResponse.fromJson(raw);
    }

    throw Exception(raw['message'] ?? 'Gagal mengambil data aset');
  }

  Future<List<AssetModel>> getMapAssets(
    String token, {
    String? search,
    int? provinceId,
    int? regencyId,
    int? districtId,
    String? assetType,
    String? status,
  }) async {
    final query = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    if (provinceId != null) query['province_id'] = provinceId.toString();
    if (regencyId != null) query['regency_id'] = regencyId.toString();
    if (districtId != null) query['district_id'] = districtId.toString();

    if (assetType != null && assetType.trim().isNotEmpty) {
      query['asset_type'] = assetType.trim();
    }

    if (status != null && status.trim().isNotEmpty) {
      query['status'] = status.trim();
    }

    final uri = Uri.parse('${AppConfig.baseUrl}/assets/map')
        .replace(queryParameters: query);

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = raw['data'];

      if (data is List) {
        return data
            .map((e) => AssetModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return [];
    }

    throw Exception(raw['message'] ?? 'Gagal mengambil data marker aset');
  }

  Future<AssetDetailModel> getAssetDetail(
    String token,
    int assetId,
  ) async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/assets/$assetId'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = raw['data'];

      if (data is Map<String, dynamic>) {
        return AssetDetailModel.fromJson(data);
      }

      throw Exception('Format detail aset tidak valid');
    }

    throw Exception(raw['message'] ?? 'Gagal mengambil detail aset');
  }

  Future<Map<String, dynamic>> createAsset({
    required String token,
    required Map<String, String> fields,
    required List<File> images,
    required List<File> documents,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.baseUrl}/assets'),
    );

    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);

    for (final image in images) {
      final mimeType =
          lookupMimeType(image.path)?.split('/') ?? ['image', 'jpeg'];

      request.files.add(
        await http.MultipartFile.fromPath(
          'images[]',
          image.path,
          contentType: MediaType(mimeType[0], mimeType[1]),
        ),
      );
    }

    for (final document in documents) {
      final mimeType =
          lookupMimeType(document.path)?.split('/') ??
          ['application', 'octet-stream'];

      request.files.add(
        await http.MultipartFile.fromPath(
          'documents[]',
          document.path,
          contentType: MediaType(mimeType[0], mimeType[1]),
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return raw;
    }

    throw Exception(raw['message'] ?? 'Gagal menambahkan aset');
  }

  Future<Map<String, dynamic>> updateAsset({
    required String token,
    required int assetId,
    required Map<String, String> fields,
    required List<File> images,
    required List<File> documents,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.baseUrl}/assets/$assetId'),
    );

    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);

    for (final image in images) {
      final mimeType =
          lookupMimeType(image.path)?.split('/') ?? ['image', 'jpeg'];

      request.files.add(
        await http.MultipartFile.fromPath(
          'images[]',
          image.path,
          contentType: MediaType(mimeType[0], mimeType[1]),
        ),
      );
    }

    for (final document in documents) {
      final mimeType =
          lookupMimeType(document.path)?.split('/') ??
          ['application', 'octet-stream'];

      request.files.add(
        await http.MultipartFile.fromPath(
          'documents[]',
          document.path,
          contentType: MediaType(mimeType[0], mimeType[1]),
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return raw;
    }

    throw Exception(raw['message'] ?? 'Gagal mengubah aset');
  }

  Future<Map<String, dynamic>> deleteAsset({
    required String token,
    required int assetId,
  }) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.baseUrl}/assets/$assetId'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return raw;
    }

    throw Exception(raw['message'] ?? 'Gagal menghapus aset');
  }

  Future<Map<String, dynamic>> deleteAssetImage({
    required String token,
    required int assetId,
    required int imageId,
  }) async {
    final response = await http.delete(
      Uri.parse('${AppConfig.baseUrl}/assets/$assetId/images/$imageId'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return raw;
    }

    throw Exception(raw['message'] ?? 'Gagal menghapus gambar aset');
  }

  Future<Map<String, dynamic>> deleteAssetDocument({
    required String token,
    required int assetId,
    required int documentId,
  }) async {
    final response = await http.delete(
      Uri.parse(
        '${AppConfig.baseUrl}/assets/$assetId/documents/$documentId',
      ),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final raw = _decodeResponse(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return raw;
    }

    throw Exception(raw['message'] ?? 'Gagal menghapus dokumen aset');
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.body.isEmpty) {
      return {};
    }

    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return {
      'data': decoded,
    };
  }
}