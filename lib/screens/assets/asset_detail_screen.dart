import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/asset_detail_model.dart';
import '../../providers/asset_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/asset_service.dart';
import 'asset_form_screen.dart';

class AssetDetailScreen extends StatefulWidget {
  final int assetId;

  const AssetDetailScreen({
    super.key,
    required this.assetId,
  });

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  final AssetService _service = AssetService();

  AssetDetailModel? asset;
  bool loading = true;
  String? errorMessage;
  bool deletingImage = false;
  bool deletingDocument = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      setState(() {
        loading = true;
        errorMessage = null;
      });

      final token = context.read<AuthProvider>().token!;
      final result = await _service.getAssetDetail(token, widget.assetId);

      if (!mounted) return;

      setState(() {
        asset = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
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

  IconData _documentIcon(String typeOrName) {
    final value = typeOrName.toLowerCase();

    if (value == 'pdf' || value.endsWith('.pdf')) {
      return Icons.picture_as_pdf_rounded;
    }

    if (value == 'xls' ||
        value == 'xlsx' ||
        value.endsWith('.xls') ||
        value.endsWith('.xlsx')) {
      return Icons.table_chart_rounded;
    }

    return Icons.description_rounded;
  }

  Future<void> _openMaps() async {
    final item = asset;
    if (item == null || item.gmapsUrl.isEmpty) return;

    final uri = Uri.parse(item.gmapsUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openDocument(AssetDocumentModel document) async {
    if (document.url.isEmpty) return;

    final uri = Uri.parse(document.url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dokumen tidak dapat dibuka'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deleteImage(AssetImageModel image) async {
    final item = asset;
    if (item == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Gambar'),
        content: const Text('Apakah yakin ingin menghapus gambar aset ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      setState(() {
        deletingImage = true;
      });

      final token = context.read<AuthProvider>().token!;

      final result = await _service.deleteAssetImage(
        token: token,
        assetId: item.id,
        imageId: image.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gambar aset berhasil dihapus'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _loadDetail();

      if (!mounted) return;

      await context.read<AssetProvider>().loadAssets(
            token,
            page: 1,
            perPage: 1000,
          );
      await context.read<AssetProvider>().loadMapAssets(token);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          deletingImage = false;
        });
      }
    }
  }

  Future<void> _deleteDocument(AssetDocumentModel document) async {
    final item = asset;
    if (item == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Dokumen'),
        content: Text(
          'Apakah yakin ingin menghapus dokumen ${document.fileName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      setState(() {
        deletingDocument = true;
      });

      final token = context.read<AuthProvider>().token!;

      final result = await _service.deleteAssetDocument(
        token: token,
        assetId: item.id,
        documentId: document.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Dokumen aset berhasil dihapus'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _loadDetail();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          deletingDocument = false;
        });
      }
    }
  }

  void _previewImage(AssetImageModel image) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                color: Colors.black,
                padding: const EdgeInsets.only(bottom: 42),
                child: InteractiveViewer(
                  child: Image.network(
                    image.url,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      height: 260,
                      alignment: Alignment.center,
                      color: Colors.white,
                      child: const Text('Gambar gagal dimuat'),
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              left: 14,
              right: 58,
              bottom: 12,
              child: Text(
                image.uploadedAt.isEmpty
                    ? 'Upload: -'
                    : 'Upload: ${image.uploadedAt}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.55),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: const Color(0xFF2F9447)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF2F9447)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  Widget _imageGrid(AssetDetailModel item) {
    if (item.images.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAF9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 38,
              color: Color(0xFF9CA3AF),
            ),
            SizedBox(height: 8),
            Text(
              'Belum ada gambar aset',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: item.images.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final image = item.images[index];

        return GestureDetector(
          onTap: () => _previewImage(image),
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    image.url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFF3F4F6),
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
              Positioned(
                top: 5,
                right: 5,
                child: GestureDetector(
                  onTap: deletingImage ? null : () => _deleteImage(image),
                  child: Container(
                    width: 27,
                    height: 27,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 5,
                right: 5,
                bottom: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    image.uploadedAt.isEmpty ? '-' : image.uploadedAt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _documentList(AssetDetailModel item) {
    if (item.documents.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAF9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.description_outlined,
              size: 38,
              color: Color(0xFF9CA3AF),
            ),
            SizedBox(height: 8),
            Text(
              'Belum ada dokumen aset',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: item.documents.map((doc) {
        final type = doc.fileType.isEmpty ? doc.fileName : doc.fileType;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _documentIcon(type),
                  color: const Color(0xFF2F9447),
                  size: 23,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: GestureDetector(
                  onTap: () => _openDocument(doc),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        doc.uploadedAt.isEmpty
                            ? (doc.fileType.isEmpty
                                ? 'Ketuk untuk membuka dokumen'
                                : '${doc.fileType.toUpperCase()} • Ketuk untuk membuka')
                            : 'Upload: ${doc.uploadedAt}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed:
                    deletingDocument ? null : () => _deleteDocument(doc),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _loadingScreen() {
    return const Scaffold(
      backgroundColor: Color(0xFFF4F6F5),
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _errorScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F9447),
        foregroundColor: Colors.white,
        title: const Text('Detail Aset'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF374151),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return _loadingScreen();
    if (errorMessage != null) return _errorScreen();

    final item = asset!;
    final statusColor = _statusColor(item.status);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F9447),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Aset',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadDetail,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2F9447),
                      Color(0xFF23783A),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2F9447).withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 31,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ID Aset',
                            style: TextStyle(
                              color: Color(0xFFE8F5EC),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.idAsset,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        item.status.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Informasi Aset', Icons.info_outline_rounded),
                    const SizedBox(height: 14),
                    _infoTile(
                      icon: Icons.category_outlined,
                      label: 'Jenis Aset',
                      value: item.assetType,
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.map_outlined,
                      label: 'Provinsi',
                      value: item.province.toUpperCase(),
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.apartment_rounded,
                      label: 'Kota/Kabupaten',
                      value: item.regency.toUpperCase(),
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.place_outlined,
                      label: 'Kecamatan',
                      value: item.district.toUpperCase(),
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.layers_outlined,
                      label: 'Klasifikasi',
                      value: item.classification,
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.inventory_2_outlined,
                      label: 'Kelompok',
                      value: item.assetGroup,
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.square_foot_outlined,
                      label: 'Luas',
                      value: '${item.areaM2} m²',
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.my_location_outlined,
                      label: 'Latitude',
                      value: item.latitude.toString(),
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      icon: Icons.explore_outlined,
                      label: 'Longitude',
                      value: item.longitude.toString(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Deskripsi', Icons.notes_rounded),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAF9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        item.description.isEmpty ? '-' : item.description,
                        style: const TextStyle(
                          color: Color(0xFF4B5563),
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Gambar Aset', Icons.photo_library_outlined),
                    const SizedBox(height: 12),
                    _imageGrid(item),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Dokumen Aset', Icons.folder_copy_outlined),
                    const SizedBox(height: 12),
                    _documentList(item),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F9447),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _openMaps,
                  icon: const Icon(Icons.map_outlined),
                  label: const Text(
                    'Buka Peta di Google Maps',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2F9447),
                    side: const BorderSide(color: Color(0xFF2F9447)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssetFormScreen(assetId: item.id),
                      ),
                    );

                    if (!mounted) return;

                    await _loadDetail();

                    final token = context.read<AuthProvider>().token!;
                    await context.read<AssetProvider>().loadAssets(
                          token,
                          page: 1,
                          perPage: 1000,
                        );
                    await context.read<AssetProvider>().loadMapAssets(token);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(
                    'Edit Aset',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),

              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}