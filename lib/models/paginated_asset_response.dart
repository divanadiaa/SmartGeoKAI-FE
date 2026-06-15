import 'asset_model.dart';

class PaginatedAssetResponse {
  final List<AssetModel> data;
  final int currentPage;
  final int lastPage;
  final int total;

  PaginatedAssetResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory PaginatedAssetResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    List<dynamic> rawList = [];

    if (rawData is List) {
      rawList = rawData;
    } else if (rawData is Map<String, dynamic> && rawData['data'] is List) {
      rawList = rawData['data'] as List<dynamic>;
    }

    final parsedList = rawList
        .map((e) => AssetModel.fromJson(e as Map<String, dynamic>))
        .toList();

    parsedList.sort((a, b) => _compareAssetId(a.idAsset, b.idAsset));

    return PaginatedAssetResponse(
      data: parsedList,
      currentPage: _parseInt(json['current_page'], fallback: 1),
      lastPage: _parseInt(json['last_page'], fallback: 1),
      total: _parseInt(json['total'], fallback: parsedList.length),
    );
  }

  static int _parseInt(dynamic value, {required int fallback}) {
    if (value == null) return fallback;
    return int.tryParse(value.toString()) ?? fallback;
  }

  static int _compareAssetId(String a, String b) {
    final aParts = a.split('.');
    final bParts = b.split('.');

    final maxLength = aParts.length > bParts.length ? aParts.length : bParts.length;

    for (int i = 0; i < maxLength; i++) {
      final aPart = i < aParts.length ? aParts[i] : '0';
      final bPart = i < bParts.length ? bParts[i] : '0';

      final aNum = int.tryParse(aPart);
      final bNum = int.tryParse(bPart);

      if (aNum != null && bNum != null) {
        if (aNum != bNum) return aNum.compareTo(bNum);
      } else {
        final compare = aPart.compareTo(bPart);
        if (compare != 0) return compare;
      }
    }

    return 0;
  }
}