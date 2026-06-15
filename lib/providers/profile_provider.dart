import 'package:flutter/material.dart';

import '../models/asset_history_model.dart';
import '../services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _service = ProfileService();

  bool loading = false;
  bool passwordLoading = false;
  List<AssetHistoryModel> histories = [];

  Future<void> loadHistories(String token) async {
    loading = true;
    notifyListeners();

    try {
      histories = await _service.getHistories(token);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    passwordLoading = true;
    notifyListeners();

    try {
      return await _service.changePassword(
        token: token,
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
    } finally {
      passwordLoading = false;
      notifyListeners();
    }
  }
}