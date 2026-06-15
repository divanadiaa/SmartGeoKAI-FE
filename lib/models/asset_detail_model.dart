class AssetImageModel {
  final int id;
  final String url;
  final String fileName;
  final dynamic fileSize;
  final String uploadedAt;

  AssetImageModel({
    required this.id,
    required this.url,
    required this.fileName,
    required this.fileSize,
    required this.uploadedAt,
  });

  factory AssetImageModel.fromJson(Map<String, dynamic> json) {
    return AssetImageModel(
      id: json['id'] ?? 0,
      url: json['url'] ?? '',
      fileName: json['file_name'] ?? '',
      fileSize: json['file_size'],
      uploadedAt: json['uploaded_at'] ?? '',
    );
  }
}

class AssetDocumentModel {
  final int id;
  final String url;
  final String fileName;
  final dynamic fileSize;
  final String fileType;
  final String uploadedAt;

  AssetDocumentModel({
    required this.id,
    required this.url,
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    required this.uploadedAt,
  });

  factory AssetDocumentModel.fromJson(Map<String, dynamic> json) {
    return AssetDocumentModel(
      id: json['id'] ?? 0,
      url: json['url'] ?? '',
      fileName: json['file_name'] ?? '',
      fileSize: json['file_size'],
      fileType: json['file_type'] ?? '',
      uploadedAt: json['uploaded_at'] ?? '',
    );
  }
}

class AssetDetailModel {
  final int id;
  final String idAsset;
  final String status;
  final int provinceId;
  final String province;
  final int regencyId;
  final String regency;
  final int districtId;
  final String district;
  final String assetType;
  final String classification;
  final String assetGroup;
  final double areaM2;
  final double latitude;
  final double longitude;
  final String description;
  final String gmapsUrl;
  final List<AssetImageModel> images;
  final List<AssetDocumentModel> documents;

  AssetDetailModel({
    required this.id,
    required this.idAsset,
    required this.status,
    required this.provinceId,
    required this.province,
    required this.regencyId,
    required this.regency,
    required this.districtId,
    required this.district,
    required this.assetType,
    required this.classification,
    required this.assetGroup,
    required this.areaM2,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.gmapsUrl,
    required this.images,
    required this.documents,
  });

  factory AssetDetailModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0;
      return double.tryParse(value.toString()) ?? 0;
    }

    final imagesRaw = (json['images'] as List<dynamic>? ?? []);
    final documentsRaw = (json['documents'] as List<dynamic>? ?? []);

    return AssetDetailModel(
      id: json['id'] ?? 0,
      idAsset: json['id_asset'] ?? '',
      status: json['status'] ?? '',
      provinceId: json['province_id'] ?? 0,
      province: json['province'] ?? '',
      regencyId: json['regency_id'] ?? 0,
      regency: json['regency'] ?? '',
      districtId: json['district_id'] ?? 0,
      district: json['district'] ?? '',
      assetType: json['asset_type'] ?? '',
      classification: json['classification'] ?? '',
      assetGroup: json['asset_group'] ?? '',
      areaM2: parseDouble(json['area_m2']),
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      description: json['description'] ?? '',
      gmapsUrl: json['gmaps_url'] ?? '',
      images: imagesRaw
          .map((e) => AssetImageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      documents: documentsRaw
          .map((e) => AssetDocumentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}