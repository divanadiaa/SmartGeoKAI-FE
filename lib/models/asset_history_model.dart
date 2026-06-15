class AssetHistoryModel {
  final int id;
  final String action;
  final String notes;
  final String createdAt;
  final String assetId;
  final String userName;

  AssetHistoryModel({
    required this.id,
    required this.action,
    required this.notes,
    required this.createdAt,
    required this.assetId,
    required this.userName,
  });

  factory AssetHistoryModel.fromJson(Map<String, dynamic> json) {
    String parseAssetId(dynamic asset) {
      if (asset is Map<String, dynamic>) {
        return asset['id_asset'] ?? '-';
      }
      return '-';
    }

    String parseUserName(dynamic user) {
      if (user is Map<String, dynamic>) {
        return user['full_name'] ?? user['name'] ?? '-';
      }
      return '-';
    }

    return AssetHistoryModel(
      id: json['id'] ?? 0,
      action: json['action'] ?? '',
      notes: json['notes'] ?? '',
      createdAt: json['created_at'] ?? '',
      assetId: parseAssetId(json['asset']),
      userName: parseUserName(json['user']),
    );
  }
}