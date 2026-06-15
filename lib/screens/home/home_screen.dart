import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../models/asset_detail_model.dart';
import '../../models/asset_model.dart';
import '../../providers/asset_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/asset_service.dart';
import '../../widgets/app_drawer.dart';
import '../assets/asset_detail_screen.dart';
import '../assets/asset_form_screen.dart';
import '../assets/asset_list_screen.dart';
import '../auth/login_screen.dart';
import '../profile/profile_screen.dart';
import 'filter_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchC = TextEditingController();
  final MapController mapController = MapController();
  final AssetService _assetService = AssetService();

  AssetModel? selectedAsset;
  AssetDetailModel? selectedAssetDetail;

  bool previewLoading = false;
  int previewImageIndex = 0;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final auth = context.read<AuthProvider>();
      final assetProvider = context.read<AssetProvider>();
      final token = auth.token!;

      await assetProvider.loadProvinces(token);
      await assetProvider.loadAssets(token, page: 1, perPage: 1000);
      await assetProvider.loadMapAssets(token);

      if (!mounted) return;
      _fitMapToAssets();
    });
  }

  @override
  void dispose() {
    searchC.dispose();
    super.dispose();
  }

  void _clearPreview() {
    if (!mounted) return;

    setState(() {
      selectedAsset = null;
      selectedAssetDetail = null;
      previewLoading = false;
      previewImageIndex = 0;
    });
  }

  Future<void> _selectAssetPreview(AssetModel asset) async {
    setState(() {
      selectedAsset = asset;
      selectedAssetDetail = null;
      previewLoading = true;
      previewImageIndex = 0;
    });

    try {
      final token = context.read<AuthProvider>().token!;
      final detail = await _assetService.getAssetDetail(token, asset.id);

      if (!mounted) return;
      if (selectedAsset?.id != asset.id) return;

      setState(() {
        selectedAssetDetail = detail;
        previewLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        previewLoading = false;
      });
    }
  }

  void _fitMapToAssets() {
    final assetProvider = context.read<AssetProvider>();

    final validAssets = assetProvider.mapAssets
        .where((asset) => asset.latitude != 0 && asset.longitude != 0)
        .toList();

    if (validAssets.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        mapController.move(assetProvider.defaultIndonesia, 5.0);
      });
      return;
    }

    if (validAssets.length == 1) {
      final asset = validAssets.first;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        mapController.move(
          LatLng(asset.latitude, asset.longitude),
          13.5,
        );
      });

      return;
    }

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

    final center = LatLng(
      (minLat + maxLat) / 2,
      (minLng + maxLng) / 2,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      mapController.move(center, 8.2);
    });
  }

  void _showSearchResultSnackbar() {
    final assetProvider = context.read<AssetProvider>();

    if (!assetProvider.lastActionWasSearchOrFilter ||
        assetProvider.resultMessage.isEmpty) {
      return;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(assetProvider.resultMessage),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _search() async {
    final auth = context.read<AuthProvider>();
    final assetProvider = context.read<AssetProvider>();

    assetProvider.search = searchC.text.trim();
    assetProvider.markSearchOrFilterApplied();

    await assetProvider.loadAssets(auth.token!, page: 1, perPage: 1000);
    await assetProvider.loadMapAssets(auth.token!);

    if (!mounted) return;

    _clearPreview();
    _fitMapToAssets();
    _showSearchResultSnackbar();
  }

  Future<void> _applyFilterResult() async {
    if (!mounted) return;

    final token = context.read<AuthProvider>().token!;
    final assetProvider = context.read<AssetProvider>();

    assetProvider.markSearchOrFilterApplied();

    await assetProvider.loadAssets(token, page: 1, perPage: 1000);
    await assetProvider.loadMapAssets(token);

    if (!mounted) return;

    _clearPreview();
    _fitMapToAssets();
    _showSearchResultSnackbar();
  }

  Future<void> _resetPage() async {
    final token = context.read<AuthProvider>().token!;
    final provider = context.read<AssetProvider>();

    searchC.clear();
    provider.resetFilter();

    await provider.loadAssets(token, page: 1, perPage: 1000);
    await provider.loadMapAssets(token);

    if (!mounted) return;

    _clearPreview();
    _fitMapToAssets();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter dan data aset berhasil direset'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _openAddAsset() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AssetFormScreen()),
    );

    if (!mounted) return;

    final token = context.read<AuthProvider>().token!;

    await context.read<AssetProvider>().loadAssets(
          token,
          page: 1,
          perPage: 1000,
        );

    await context.read<AssetProvider>().loadMapAssets(token);

    if (!mounted) return;

    _clearPreview();

    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      _fitMapToAssets();
    });
  }

  Color _markerColor(String status) {
    switch (status.toLowerCase()) {
      case 'clear':
        return const Color(0xFF16A34A);
      case 'proses':
        return const Color(0xFFF59E0B);
      case 'masalah':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFDC2626);
    }
  }

  Widget _buildMarker(AssetModel asset) {
    final color = _markerColor(asset.status);

    final bool isBuilding =
        asset.assetType.toLowerCase().contains('bangunan');

    final IconData typeIcon =
        isBuilding ? Icons.apartment_rounded : Icons.terrain_rounded;

    return SizedBox(
      width: 42,
      height: 52,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Icon(
              Icons.location_pin,
              size: 42,
              color: color,
            ),
          ),
          Positioned(
            top: 0,
            right: 2,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: color,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                typeIcon,
                size: 13,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackPreviewImage(AssetModel asset) {
    final color = _markerColor(asset.status);

    final bool isBuilding =
        asset.assetType.toLowerCase().contains('bangunan');

    return Container(
      color: color.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(
        isBuilding ? Icons.apartment_rounded : Icons.terrain_rounded,
        size: 34,
        color: color,
      ),
    );
  }

  Widget _previewImageArea(AssetModel asset) {
    final detail = selectedAssetDetail;
    final images = detail?.images ?? [];

    if (previewLoading) {
      final thumbnail = asset.thumbnailUrl ?? '';

      if (thumbnail.isNotEmpty) {
        return Image.network(
          thumbnail,
          width: double.infinity,
          height: 78,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackPreviewImage(asset),
        );
      }

      return _fallbackPreviewImage(asset);
    }

    if (images.isEmpty) {
      final thumbnail = asset.thumbnailUrl ?? '';

      if (thumbnail.isNotEmpty) {
        return Image.network(
          thumbnail,
          width: double.infinity,
          height: 78,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackPreviewImage(asset),
        );
      }

      return _fallbackPreviewImage(asset);
    }

    return Stack(
      children: [
        PageView.builder(
          itemCount: images.length,
          onPageChanged: (index) {
            setState(() {
              previewImageIndex = index;
            });
          },
          itemBuilder: (context, index) {
            final image = images[index];

            return Image.network(
              image.url,
              width: double.infinity,
              height: 78,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallbackPreviewImage(asset),
            );
          },
        ),
        if (images.length > 1)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.58),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '${previewImageIndex + 1}/${images.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        if (images.length > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (index) {
                final active = previewImageIndex == index;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: active ? 16 : 6,
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: active
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
          ),
        if (previewLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.16),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _mapPreviewCard() {
    final asset = selectedAsset;

    if (asset == null) {
      return const SizedBox.shrink();
    }

    final color = _markerColor(asset.status);

    return Positioned(
      left: 34,
      right: 34,
      bottom: 14,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () async {
            final assetId = asset.id;

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AssetDetailScreen(assetId: assetId),
              ),
            );

            if (!mounted) return;

            final token = context.read<AuthProvider>().token!;

            await context.read<AssetProvider>().loadAssets(
                  token,
                  page: 1,
                  perPage: 1000,
                );

            await context.read<AssetProvider>().loadMapAssets(token);

            if (!mounted) return;

            _clearPreview();
            _fitMapToAssets();
          },
          child: Container(
            height: 166,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                children: [
                  SizedBox(
                    height: 78,
                    width: double.infinity,
                    child: _previewImageArea(asset),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  asset.idAsset,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        asset.status,
                                        style: TextStyle(
                                          color: color,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        asset.assetType,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFF6B7280),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  '${asset.districtName}, ${asset.regencyName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5EC),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Color(0xFF2F9447),
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 38,
      height: 38,
      margin: const EdgeInsets.only(left: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 21),
      ),
    );
  }

  Widget _bottomNavItem({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 30,
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xFFE8F5EC)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                size: 22,
                color:
                    active ? const Color(0xFF2F9447) : const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active
                    ? const Color(0xFF2F9447)
                    : const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultInfo(AssetProvider assetProvider) {
    if (!assetProvider.lastActionWasSearchOrFilter ||
        assetProvider.resultMessage.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F6EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC7E7CF)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 19,
            color: Color(0xFF2F9447),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              assetProvider.resultMessage,
              style: const TextStyle(
                color: Color(0xFF205F2E),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assetProvider = context.watch<AssetProvider>();

    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: const Color(0xFFF4F6F5),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2F9447),
                    Color(0xFF23783A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2F9447).withValues(alpha: 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Builder(
                        builder: (context) => Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => Scaffold.of(context).openDrawer(),
                            icon: const Icon(
                              Icons.menu_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Peta Aset KAI',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Monitoring aset Daop 6 Yogyakarta',
                              style: TextStyle(
                                color: Color(0xFFE8F5EC),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _topIconButton(
                        icon: Icons.refresh_rounded,
                        onTap: _resetPage,
                      ),
                      _topIconButton(
                        icon: Icons.logout_rounded,
                        onTap: _logout,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchC,
                      onSubmitted: (_) => _search(),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF6B7280),
                        ),
                        hintText: 'Cari ID aset atau lokasi...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                        suffixIcon: IconButton(
                          onPressed: _search,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Color(0xFF2F9447),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF2F9447),
                          side: const BorderSide(color: Color(0xFFD7E9DC)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () async {
                          await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const FilterSheet(),
                          );

                          if (!mounted) return;
                          await _applyFilterResult();
                        },
                        icon: const Icon(Icons.tune_rounded, size: 20),
                        label: const Text(
                          'Filter Aset',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 50,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F9447),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: _openAddAsset,
                      child: const Icon(Icons.add_rounded, size: 26),
                    ),
                  ),
                ],
              ),
            ),
            _buildResultInfo(assetProvider),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 16,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: (assetProvider.loading || assetProvider.loadingMap)
                        ? const Center(child: CircularProgressIndicator())
                        : Stack(
                            children: [
                              FlutterMap(
                                mapController: mapController,
                                options: MapOptions(
                                  initialCenter:
                                      assetProvider.defaultIndonesia,
                                  initialZoom: 4.8,
                                  onTap: (_, __) => _clearPreview(),
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate:
                                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                    userAgentPackageName:
                                        'com.example.smartgeokai_mobile',
                                  ),
                                  MarkerLayer(
                                    markers: assetProvider.mapAssets
                                        .where((asset) =>
                                            asset.latitude != 0 &&
                                            asset.longitude != 0)
                                        .map((asset) {
                                      return Marker(
                                        point: LatLng(
                                          asset.latitude,
                                          asset.longitude,
                                        ),
                                        width: 42,
                                        height: 52,
                                        child: GestureDetector(
                                          onTap: () {
                                            _selectAssetPreview(asset);
                                          },
                                          child: _buildMarker(asset),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                              _mapPreviewCard(),
                            ],
                          ),
                  ),
                ),
              ),
            ),
            Container(
              height: 76,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _bottomNavItem(
                    icon: Icons.home_rounded,
                    label: 'Beranda',
                    active: true,
                    onTap: () {},
                  ),
                  _bottomNavItem(
                    icon: Icons.list_alt_rounded,
                    label: 'Aset',
                    active: false,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AssetListScreen(),
                        ),
                      );

                      if (!mounted) return;

                      final token = context.read<AuthProvider>().token!;

                      await context.read<AssetProvider>().loadAssets(
                            token,
                            page: 1,
                            perPage: 1000,
                          );
                      await context.read<AssetProvider>().loadMapAssets(token);

                      _clearPreview();
                      _fitMapToAssets();
                    },
                  ),
                  _bottomNavItem(
                    icon: Icons.add_circle_rounded,
                    label: 'Tambah',
                    active: false,
                    onTap: _openAddAsset,
                  ),
                  _bottomNavItem(
                    icon: Icons.person_rounded,
                    label: 'Profil',
                    active: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}