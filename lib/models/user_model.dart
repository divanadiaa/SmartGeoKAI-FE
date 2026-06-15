class UserModel {
  final int id;
  final String fullName;
  final String username;
  final String nip;
  final String role;
  final bool isActive;

  UserModel({
    required this.id,
    required this.fullName,
    required this.username,
    required this.nip,
    required this.role,
    required this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      username: json['username'] ?? '',
      nip: json['nip'] ?? '',
      role: json['role'] ?? '',
      isActive: json['is_active'] == true || json['is_active'] == 1,
    );
  }
}