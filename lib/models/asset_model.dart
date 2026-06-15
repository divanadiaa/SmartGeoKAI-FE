class AssetModel {
  final int id;
  final String idAsset;
  final String status;
  final String provinceName;
  final String regencyName;
  final String districtName;
  final String assetType;
  final String classification;
  final String assetGroup;
  final double areaM2;
  final double latitude;
  final double longitude;
  final String? thumbnailUrl;
  final String description;

  AssetModel({
    required this.id,
    required this.idAsset,
    required this.status,
    required this.provinceName,
    required this.regencyName,
    required this.districtName,
    required this.assetType,
    required this.classification,
    required this.assetGroup,
    required this.areaM2,
    required this.latitude,
    required this.longitude,
    required this.thumbnailUrl,
    required this.description,
  });

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;
    return double.tryParse(value.toString()) ?? 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static String _parseRegionName(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is Map<String, dynamic>) {
      return (value['name'] ?? '').toString();
    }
    return '';
  }

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    final provinceName = _parseRegionName(json['province']).isNotEmpty
        ? _parseRegionName(json['province'])
        : _parseString(json['province_name']);

    final regencyName = _parseRegionName(json['regency']).isNotEmpty
        ? _parseRegionName(json['regency'])
        : _parseString(json['regency_name']);

    final districtName = _parseRegionName(json['district']).isNotEmpty
        ? _parseRegionName(json['district'])
        : _parseString(json['district_name']);

    return AssetModel(
      id: json['id'] ?? 0,
      idAsset: _parseString(json['id_asset']),
      status: _parseString(json['status']),
      provinceName: provinceName,
      regencyName: regencyName,
      districtName: districtName,
      assetType: _parseString(json['asset_type']),
      classification: _parseString(json['classification']),
      assetGroup: _parseString(json['asset_group']),
      areaM2: _parseDouble(json['area_m2']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      thumbnailUrl: json['thumbnail_url']?.toString(),
      description: _parseString(json['description']),
    );
  }
}