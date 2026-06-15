import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/asset_model.dart';
import '../../providers/asset_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/asset_service.dart';
import '../home/filter_sheet.dart';
import '../profile/profile_screen.dart';
import 'asset_detail_screen.dart';
import 'asset_form_screen.dart';

class AssetListScreen extends StatefulWidget {
  const AssetListScreen({super.key});

  @override
  State<AssetListScreen> createState() => _AssetListScreenState();
}

class _AssetListScreenState extends State<AssetListScreen> {
  final TextEditingController searchC = TextEditingController();
  final AssetService _assetService = AssetService();

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final token = context.read<AuthProvider>().token!;
      final provider = context.read<AssetProvider>();

      searchC.text = provider.search;
      await provider.loadAssets(
        token,
        page: 1,
        perPage: 1000,
      );
    });
  }

  @override
  void dispose() {
    searchC.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'clear':
        return const Color(0xFF16A34A);
      case 'proses':
        return const Color(0xFFF59E0B);
      case 'masalah':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }

  Future<void> _search() async {
    final provider = context.read<AssetProvider>();
    final token = context.read<AuthProvider>().token!;

    provider.search = searchC.text.trim();
    provider.markSearchOrFilterApplied();

    await provider.loadAssets(
      token,
      page: 1,
      perPage: 1000,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (provider.resultMessage.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.resultMessage),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _refreshCurrentPage() async {
    final provider = context.read<AssetProvider>();
    final token = context.read<AuthProvider>().token!;

    await provider.loadAssets(
      token,
      page: 1,
      perPage: 1000,
    );
  }

  Future<void> _deleteAsset(int assetId) async {
    final token = context.read<AuthProvider>().token!;
    final provider = context.read<AssetProvider>();

    try {
      final result = await _assetService.deleteAsset(
        token: token,
        assetId: assetId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Aset berhasil dihapus',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await provider.loadAssets(
        token,
        page: 1,
        perPage: 1000,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmDelete(AssetModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Hapus Aset'),
        content: Text(
          'Apakah yakin menghapus aset ${item.idAsset}?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteAsset(item.id);
    }
  }

  void _showActionPopup(AssetModel item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(Icons.visibility_outlined),
                  title: const Text('Detail Aset'),
                  onTap: () async {
                    Navigator.pop(context);

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssetDetailScreen(
                          assetId: item.id,
                        ),
                      ),
                    );

                    if (!mounted) return;
                    await _refreshCurrentPage();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit Aset'),
                  onTap: () async {
                    Navigator.pop(context);

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssetFormScreen(
                          assetId: item.id,
                        ),
                      ),
                    );

                    if (!mounted) return;
                    await _refreshCurrentPage();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                  title: const Text('Hapus Aset'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _confirmDelete(item);
                  },
                ),
                ListTile(
                  title: const Center(
                    child: Text(
                      'Batal',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _assetCard(AssetModel item) {
    final statusColor = _statusColor(item.status);

    final alamat = [
      item.provinceName,
      item.regencyName,
      item.districtName,
    ]
        .where((e) => e.trim().isNotEmpty)
        .map((e) => e.toUpperCase())
        .join(', ');

    return GestureDetector(
      onTap: () => _showActionPopup(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: statusColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.idAsset,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jenis Aset: ${item.assetType.isEmpty ? '-' : item.assetType}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alamat.isEmpty ? '-' : alamat,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.square_foot_outlined,
                        size: 14,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${item.areaM2.toStringAsFixed(1)} m²',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                item.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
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
                color: active ? const Color(0xFFE8F5EC) : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                size: 22,
                color: active
                    ? const Color(0xFF2F9447)
                    : const Color(0xFF6B7280),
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

  Widget _buildResultInfo(AssetProvider provider) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Text(
        'Ditemukan ${provider.total} aset',
        style: const TextStyle(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssetProvider>();
    final token = context.read<AuthProvider>().token!;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F9447),
        foregroundColor: Colors.white,
        title: const Text('Daftar Aset'),
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF2F9447),
            padding: const EdgeInsets.fromLTRB(
              14,
              0,
              14,
              16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: searchC,
                      onSubmitted: (_) => _search(),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                        ),
                        hintText: 'Cari aset...',
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        suffixIcon: IconButton(
                          onPressed: _search,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () async {
                      await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const FilterSheet(),
                      );

                      if (!mounted) return;

                      provider.markSearchOrFilterApplied();

                      await provider.loadAssets(
                        token,
                        page: 1,
                        perPage: 1000,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: provider.loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshCurrentPage,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: provider.assets.isEmpty
                          ? ListView(
                              children: const [
                                SizedBox(height: 150),
                                Center(
                                  child: Text(
                                    'Belum ada data aset',
                                  ),
                                ),
                              ],
                            )
                          : ListView(
                              children: [
                                _buildResultInfo(provider),
                                ...provider.assets.map(
                                  _assetCard,
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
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
              active: false,
              onTap: () {
                Navigator.pop(context);
              },
            ),
            _bottomNavItem(
              icon: Icons.list_alt_rounded,
              label: 'Aset',
              active: true,
              onTap: () {},
            ),
            _bottomNavItem(
              icon: Icons.add_circle_rounded,
              label: 'Tambah',
              active: false,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AssetFormScreen(),
                  ),
                );

                if (!mounted) return;

                await provider.loadAssets(
                  token,
                  page: 1,
                  perPage: 1000,
                );
              },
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
    );
  }
}