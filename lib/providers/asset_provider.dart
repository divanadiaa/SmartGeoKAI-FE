import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/asset_model.dart';
import '../models/region_model.dart';
import '../services/asset_service.dart';
import '../services/region_service.dart';

class AssetProvider extends ChangeNotifier {
  final AssetService _assetService = AssetService();
  final RegionService _regionService = RegionService();

  bool loading = false;
  bool loadingMap = false;

  List<AssetModel> assets = [];
  List<AssetModel> mapAssets = [];
  List<RegionModel> provinces = [];
  List<RegionModel> regencies = [];
  List<RegionModel> districts = [];

  int? selectedProvinceId;
  int? selectedRegencyId;
  int? selectedDistrictId;
  String? selectedAssetType;
  String? selectedStatus;
  String search = '';

  int currentPage = 1;
  int lastPage = 1;
  int total = 0;

  String resultMessage = '';
  bool lastActionWasSearchOrFilter = false;

  Future<void> loadAssets(
    String token, {
    int page = 1,
    int perPage = 10,
  }) async {
    loading = true;
    notifyListeners();

    try {
      final response = await _assetService.getAssets(
        token,
        search: search,
        provinceId: selectedProvinceId,
        regencyId: selectedRegencyId,
        districtId: selectedDistrictId,
        assetType: selectedAssetType,
        status: selectedStatus,
        page: page,
        perPage: perPage,
      );

      assets = response.data;
      currentPage = response.currentPage;
      lastPage = response.lastPage;
      total = response.total;
      resultMessage = _buildResultMessage();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMapAssets(String token) async {
    loadingMap = true;
    notifyListeners();

    try {
      mapAssets = await _assetService.getMapAssets(
        token,
        search: search,
        provinceId: selectedProvinceId,
        regencyId: selectedRegencyId,
        districtId: selectedDistrictId,
        assetType: selectedAssetType,
        status: selectedStatus,
      );
    } finally {
      loadingMap = false;
      notifyListeners();
    }
  }

  Future<void> loadProvinces(String token) async {
    provinces = await _regionService.getProvinces(token);
    notifyListeners();
  }

  Future<void> loadRegencies(String token, int provinceId) async {
    regencies = await _regionService.getRegencies(token, provinceId);
    districts = [];
    selectedRegencyId = null;
    selectedDistrictId = null;
    notifyListeners();
  }

  Future<void> loadDistricts(String token, int regencyId) async {
    districts = await _regionService.getDistricts(token, regencyId);
    selectedDistrictId = null;
    notifyListeners();
  }

  void resetFilter() {
    selectedProvinceId = null;
    selectedRegencyId = null;
    selectedDistrictId = null;
    selectedAssetType = null;
    selectedStatus = null;
    search = '';
    regencies = [];
    districts = [];
    currentPage = 1;
    lastActionWasSearchOrFilter = false;
    resultMessage = '';
    notifyListeners();
  }

  void markSearchOrFilterApplied() {
    lastActionWasSearchOrFilter = true;
    resultMessage = _buildResultMessage();
    notifyListeners();
  }

  void clearSearchResultState() {
    lastActionWasSearchOrFilter = false;
    resultMessage = '';
    notifyListeners();
  }

  bool get hasActiveFilter {
    return selectedProvinceId != null ||
        selectedRegencyId != null ||
        selectedDistrictId != null ||
        (selectedAssetType != null && selectedAssetType!.trim().isNotEmpty) ||
        (selectedStatus != null && selectedStatus!.trim().isNotEmpty);
  }

  bool get hasSearchKeyword => search.trim().isNotEmpty;

  bool get hasMarkers => mapAssets.isNotEmpty;

  LatLng get defaultIndonesia => const LatLng(-2.5, 118.0);

  LatLngBounds? get markerBounds {
    final validAssets = mapAssets
        .where((asset) => asset.latitude != 0 && asset.longitude != 0)
        .toList();

    if (validAssets.isEmpty) return null;

    double minLat = validAssets.first.latitude;
    double maxLat = validAssets.first.latitude;
    double minLng = validAssets.first.longitude;
    double maxLng = validAssets.first.longitude;

    for (final asset in validAssets) {
      if (asset.latitude < minLat) minLat = asset.latitude;
      if (asset.latitude > maxLat) maxLat = asset.latitude;
      if (asset.longitude < minLng) minLng = asset.longitude;
      if (asset.longitude > maxLng) maxLng = asset.longitude;
    }

    return LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );
  }

  AssetModel? get firstAssetWithCoordinate {
    try {
      return mapAssets.firstWhere(
        (asset) => asset.latitude != 0 && asset.longitude != 0,
      );
    } catch (_) {
      return null;
    }
  }

  String _buildResultMessage() {
    final hasSearch = hasSearchKeyword;
    final hasFilter = hasActiveFilter;

    if (!hasSearch && !hasFilter) {
      return '';
    }

    if (hasSearch && hasFilter) {
      return total > 0
          ? 'Ditemukan $total aset dari hasil pencarian dan filter'
          : 'Tidak ada aset yang cocok dengan pencarian dan filter';
    }

    if (hasSearch) {
      return total > 0
          ? 'Ditemukan $total aset dari pencarian'
          : 'Tidak ada aset yang cocok dengan kata kunci pencarian';
    }

    return total > 0
        ? 'Ditemukan $total aset dari filter'
        : 'Tidak ada aset yang cocok dengan filter';
  }
}