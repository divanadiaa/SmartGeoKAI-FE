import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/asset_detail_model.dart';
import '../../models/region_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/asset_service.dart';
import '../../services/region_service.dart';

class AssetFormScreen extends StatefulWidget {
  final int? assetId;

  const AssetFormScreen({
    super.key,
    this.assetId,
  });

  @override
  State<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends State<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final AssetService _assetService = AssetService();
  final RegionService _regionService = RegionService();

  final idAssetC = TextEditingController();
  final areaC = TextEditingController();
  final latitudeC = TextEditingController();
  final longitudeC = TextEditingController();
  final descriptionC = TextEditingController();

  List<RegionModel> provinces = [];
  List<RegionModel> regencies = [];
  List<RegionModel> districts = [];

  int? provinceId;
  int? regencyId;
  int? districtId;
  String? assetType;
  String? classification;
  String? assetGroup;
  String? status;

  bool loading = false;
  bool loadingInitial = false;
  bool deletingImage = false;
  bool deletingDocument = false;

  List<File> pickedImages = [];
  List<File> pickedDocuments = [];
  AssetDetailModel? existingAsset;

  bool get isEdit => widget.assetId != null;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    idAssetC.dispose();
    areaC.dispose();
    latitudeC.dispose();
    longitudeC.dispose();
    descriptionC.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final token = context.read<AuthProvider>().token!;

    setState(() => loadingInitial = true);

    provinces = await _regionService.getProvinces(token);

    if (isEdit) {
      existingAsset = await _assetService.getAssetDetail(token, widget.assetId!);

      idAssetC.text = existingAsset!.idAsset;
      areaC.text = existingAsset!.areaM2.toString();
      latitudeC.text = existingAsset!.latitude.toString();
      longitudeC.text = existingAsset!.longitude.toString();
      descriptionC.text = existingAsset!.description;

      provinceId = existingAsset!.provinceId;
      regencyId = existingAsset!.regencyId;
      districtId = existingAsset!.districtId;
      assetType = existingAsset!.assetType;
      classification = existingAsset!.classification;
      assetGroup = existingAsset!.assetGroup;
      status = existingAsset!.status;

      regencies = await _regionService.getRegencies(token, provinceId!);
      districts = await _regionService.getDistricts(token, regencyId!);
    }

    setState(() => loadingInitial = false);
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage();

    if (files.isEmpty) return;

    setState(() {
      pickedImages.addAll(files.map((e) => File(e.path)).toList());

      if ((pickedImages.length + (existingAsset?.images.length ?? 0)) > 10) {
        final maxNew = 10 - (existingAsset?.images.length ?? 0);
        pickedImages = pickedImages.take(maxNew.clamp(0, 10)).toList();
      }
    });
  }

  Future<void> _pickDocuments() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx'],
    );

    if (result == null || result.files.isEmpty) return;

    final files = result.files
        .where((e) => e.path != null)
        .map((e) => File(e.path!))
        .toList();

    setState(() {
      pickedDocuments.addAll(files);

      if ((pickedDocuments.length + (existingAsset?.documents.length ?? 0)) > 10) {
        final maxNew = 10 - (existingAsset?.documents.length ?? 0);
        pickedDocuments = pickedDocuments.take(maxNew.clamp(0, 10)).toList();
      }
    });
  }

  Future<void> _deleteOldImage(AssetImageModel image) async {
    if (!isEdit || existingAsset == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Gambar'),
        content: const Text('Apakah yakin ingin menghapus gambar ini?'),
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

    if (confirmed != true) return;

    final token = context.read<AuthProvider>().token!;

    setState(() => deletingImage = true);

    try {
      final result = await _assetService.deleteAssetImage(
        token: token,
        assetId: widget.assetId!,
        imageId: image.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gambar berhasil dihapus'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      existingAsset = await _assetService.getAssetDetail(token, widget.assetId!);
      setState(() {});
    } finally {
      if (mounted) setState(() => deletingImage = false);
    }
  }

  Future<void> _deleteOldDocument(AssetDocumentModel document) async {
    if (!isEdit || existingAsset == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Dokumen'),
        content: Text('Apakah yakin ingin menghapus dokumen ${document.fileName}?'),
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

    if (confirmed != true) return;

    final token = context.read<AuthProvider>().token!;

    setState(() => deletingDocument = true);

    try {
      final result = await _assetService.deleteAssetDocument(
        token: token,
        assetId: widget.assetId!,
        documentId: document.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Dokumen berhasil dihapus'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      existingAsset = await _assetService.getAssetDetail(token, widget.assetId!);
      setState(() {});
    } finally {
      if (mounted) setState(() => deletingDocument = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (provinceId == null || regencyId == null || districtId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Provinsi, kota/kabupaten, dan kecamatan wajib dipilih'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (assetType == null ||
        classification == null ||
        assetGroup == null ||
        status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Detail aset wajib dipilih lengkap'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final totalImages = (existingAsset?.images.length ?? 0) + pickedImages.length;
    if (totalImages > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Total gambar maksimal 10'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final totalDocuments =
        (existingAsset?.documents.length ?? 0) + pickedDocuments.length;
    if (totalDocuments > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Total dokumen maksimal 10'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final token = context.read<AuthProvider>().token!;

    final fields = <String, String>{
      'id_asset': idAssetC.text.trim(),
      'province_id': provinceId.toString(),
      'regency_id': regencyId.toString(),
      'district_id': districtId.toString(),
      'asset_type': assetType ?? '',
      'classification': classification ?? '',
      'asset_group': assetGroup ?? '',
      'status': status ?? '',
      'area_m2': areaC.text.trim(),
      'latitude': latitudeC.text.trim(),
      'longitude': longitudeC.text.trim(),
      'description': descriptionC.text.trim(),
    };

    setState(() => loading = true);

    try {
      final result = isEdit
          ? await _assetService.updateAsset(
              token: token,
              assetId: widget.assetId!,
              fields: fields,
              images: pickedImages,
              documents: pickedDocuments,
            )
          : await _assetService.createAsset(
              token: token,
              fields: fields,
              images: pickedImages,
              documents: pickedDocuments,
            );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Berhasil disimpan'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Color _statusColor(String value) {
    switch (value.toLowerCase()) {
      case 'clear':
        return const Color(0xFF16A34A);
      case 'proses':
        return const Color(0xFFF59E0B);
      case 'masalah':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _fileName(File file) {
    return file.path.split(Platform.pathSeparator).last;
  }

  IconData _documentIcon(String typeOrName) {
    final value = typeOrName.toLowerCase();

    if (value.endsWith('.pdf') || value == 'pdf') {
      return Icons.picture_as_pdf_rounded;
    }
    if (value.endsWith('.xls') || value.endsWith('.xlsx') || value == 'xls' || value == 'xlsx') {
      return Icons.table_chart_rounded;
    }
    return Icons.description_rounded;
  }

  Widget _section({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EC),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: const Color(0xFF2F9447), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 20, color: const Color(0xFF6B7280)),
      filled: true,
      fillColor: const Color(0xFFF8FAF9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2F9447), width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.4),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: (value) =>
            value == null || value.trim().isEmpty ? '$hint wajib diisi' : null,
        decoration: _decoration(hint, icon: icon),
      ),
    );
  }

  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        isExpanded: true,
        decoration: _decoration(hint, icon: icon),
      ),
    );
  }

  Widget _statusPreview() {
    final value = status;
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    final color = _statusColor(value);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 11, color: color),
          const SizedBox(width: 8),
          Text(
            'Status dipilih: ${value.toUpperCase()}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageTile({
    required Widget image,
    required VoidCallback onDelete,
    bool deleting = false,
  }) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(width: 92, height: 92, child: image),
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
            onTap: deleting ? null : onDelete,
            child: Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: deleting
                  ? const Padding(
                      padding: EdgeInsets.all(6),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.close_rounded, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyImageBox() {
    return Container(
      width: double.infinity,
      height: 106,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported_outlined, color: Color(0xFF9CA3AF), size: 32),
          SizedBox(height: 6),
          Text(
            'Belum ada gambar',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageSectionContent() {
    final hasOldImages =
        isEdit && existingAsset != null && existingAsset!.images.isNotEmpty;
    final hasNewImages = pickedImages.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasOldImages) ...[
          const Text(
            'Gambar Saat Ini',
            style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: existingAsset!.images.map((img) {
              return _imageTile(
                deleting: deletingImage,
                image: Image.network(
                  img.url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFF3F4F6),
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image_outlined, color: Color(0xFF9CA3AF)),
                  ),
                ),
                onDelete: () => _deleteOldImage(img),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
        ],
        if (hasNewImages) ...[
          const Text(
            'Gambar Baru',
            style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: pickedImages.asMap().entries.map((entry) {
              final index = entry.key;
              final file = entry.value;

              return _imageTile(
                image: Image.file(file, fit: BoxFit.cover),
                onDelete: () {
                  setState(() => pickedImages.removeAt(index));
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
        ],
        if (!hasOldImages && !hasNewImages) ...[
          _emptyImageBox(),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2F9447),
              side: const BorderSide(color: Color(0xFF2F9447)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: _pickImages,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text(
              'Tambah Gambar',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Maksimal 10 gambar untuk setiap aset.',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _documentTile({
    required String fileName,
    required String fileType,
    required VoidCallback onDelete,
    bool deleting = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _documentIcon(fileType.isEmpty ? fileName : fileType),
              color: const Color(0xFF2F9447),
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              fileName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: deleting ? null : onDelete,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFDC2626),
                shape: BoxShape.circle,
              ),
              child: deleting
                  ? const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.close_rounded, color: Colors.white, size: 17),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyDocumentBox() {
    return Container(
      width: double.infinity,
      height: 106,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, color: Color(0xFF9CA3AF), size: 32),
          SizedBox(height: 6),
          Text(
            'Belum ada dokumen',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _documentSectionContent() {
    final hasOldDocuments =
        isEdit && existingAsset != null && existingAsset!.documents.isNotEmpty;
    final hasNewDocuments = pickedDocuments.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasOldDocuments) ...[
          const Text(
            'Dokumen Saat Ini',
            style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 10),
          ...existingAsset!.documents.map((doc) {
            return _documentTile(
              fileName: doc.fileName,
              fileType: doc.fileType,
              deleting: deletingDocument,
              onDelete: () => _deleteOldDocument(doc),
            );
          }),
          const SizedBox(height: 8),
        ],
        if (hasNewDocuments) ...[
          const Text(
            'Dokumen Baru',
            style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 10),
          ...pickedDocuments.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;

            return _documentTile(
              fileName: _fileName(file),
              fileType: _fileName(file),
              onDelete: () {
                setState(() => pickedDocuments.removeAt(index));
              },
            );
          }),
          const SizedBox(height: 8),
        ],
        if (!hasOldDocuments && !hasNewDocuments) ...[
          _emptyDocumentBox(),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2F9447),
              side: const BorderSide(color: Color(0xFF2F9447)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: _pickDocuments,
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text(
              'Tambah Dokumen',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Format PDF, DOC, DOCX, XLS, XLSX. Maksimal 10 dokumen.',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2F9447), Color(0xFF23783A)],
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
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              isEdit ? Icons.edit_location_alt_rounded : Icons.add_location_alt_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? 'Edit Aset' : 'Tambah Aset Baru',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Lengkapi data aset sesuai kondisi lapangan',
                  style: TextStyle(
                    color: Color(0xFFE8F5EC),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingScreen() {
    return const Scaffold(
      backgroundColor: Color(0xFFF4F6F5),
      body: Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loadingInitial) return _loadingScreen();

    final token = context.read<AuthProvider>().token!;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F9447),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isEdit ? 'Edit Aset' : 'Tambah Aset',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _headerCard(),
              _section(
                title: 'Informasi Dasar',
                icon: Icons.info_outline_rounded,
                child: _textField(
                  idAssetC,
                  'ID Aset',
                  icon: Icons.confirmation_number_outlined,
                ),
              ),
              _section(
                title: 'Lokasi',
                icon: Icons.location_on_outlined,
                child: Column(
                  children: [
                    _dropdown<int>(
                      value: provinceId,
                      hint: 'Provinsi',
                      icon: Icons.map_outlined,
                      items: provinces
                          .map((e) => DropdownMenuItem<int>(
                                value: e.id,
                                child: Text(e.name),
                              ))
                          .toList(),
                      onChanged: (val) async {
                        setState(() {
                          provinceId = val;
                          regencyId = null;
                          districtId = null;
                          regencies = [];
                          districts = [];
                        });

                        if (val != null) {
                          regencies = await _regionService.getRegencies(token, val);
                          setState(() {});
                        }
                      },
                    ),
                    _dropdown<int>(
                      value: regencyId,
                      hint: 'Kota/Kabupaten',
                      icon: Icons.apartment_rounded,
                      items: regencies
                          .map((e) => DropdownMenuItem<int>(
                                value: e.id,
                                child: Text(e.name),
                              ))
                          .toList(),
                      onChanged: (val) async {
                        setState(() {
                          regencyId = val;
                          districtId = null;
                          districts = [];
                        });

                        if (val != null) {
                          districts = await _regionService.getDistricts(token, val);
                          setState(() {});
                        }
                      },
                    ),
                    _dropdown<int>(
                      value: districtId,
                      hint: 'Kecamatan',
                      icon: Icons.place_outlined,
                      items: districts
                          .map((e) => DropdownMenuItem<int>(
                                value: e.id,
                                child: Text(e.name),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => districtId = val),
                    ),
                  ],
                ),
              ),
              _section(
                title: 'Detail Aset',
                icon: Icons.grid_view_rounded,
                child: Column(
                  children: [
                    _dropdown<String>(
                      value: assetType,
                      hint: 'Jenis Aset',
                      icon: Icons.category_outlined,
                      items: const [
                        DropdownMenuItem(value: 'Tanah', child: Text('Tanah')),
                        DropdownMenuItem(value: 'Bangunan', child: Text('Bangunan')),
                      ],
                      onChanged: (val) => setState(() => assetType = val),
                    ),
                    _dropdown<String>(
                      value: assetGroup,
                      hint: 'Kelompok',
                      icon: Icons.inventory_2_outlined,
                      items: const [
                        DropdownMenuItem(value: 'Produksi', child: Text('Produksi')),
                        DropdownMenuItem(value: 'Non Produksi', child: Text('Non Produksi')),
                      ],
                      onChanged: (val) => setState(() => assetGroup = val),
                    ),
                    _dropdown<String>(
                      value: classification,
                      hint: 'Klasifikasi',
                      icon: Icons.layers_outlined,
                      items: const [
                        DropdownMenuItem(value: 'ROW', child: Text('ROW')),
                        DropdownMenuItem(value: 'Fasilitas', child: Text('Fasilitas')),
                        DropdownMenuItem(value: 'Operasional', child: Text('Operasional')),
                      ],
                      onChanged: (val) => setState(() => classification = val),
                    ),
                    _dropdown<String>(
                      value: status,
                      hint: 'Status',
                      icon: Icons.verified_outlined,
                      items: const [
                        DropdownMenuItem(value: 'Clear', child: Text('Clear')),
                        DropdownMenuItem(value: 'Proses', child: Text('Proses')),
                        DropdownMenuItem(value: 'Masalah', child: Text('Masalah')),
                      ],
                      onChanged: (val) => setState(() => status = val),
                    ),
                    _statusPreview(),
                  ],
                ),
              ),
              _section(
                title: 'Ukuran & Koordinat',
                icon: Icons.square_foot_outlined,
                child: Column(
                  children: [
                    _textField(
                      areaC,
                      'Luas (m²)',
                      keyboardType: TextInputType.number,
                      icon: Icons.crop_square_rounded,
                    ),
                    _textField(
                      latitudeC,
                      'Latitude',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      icon: Icons.my_location_outlined,
                    ),
                    _textField(
                      longitudeC,
                      'Longitude',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      icon: Icons.explore_outlined,
                    ),
                  ],
                ),
              ),
              _section(
                title: 'Deskripsi',
                icon: Icons.description_outlined,
                child: _textField(
                  descriptionC,
                  'Deskripsi',
                  maxLines: 6,
                  icon: Icons.notes_rounded,
                ),
              ),
              _section(
                title: 'Gambar Aset',
                icon: Icons.photo_library_outlined,
                child: _imageSectionContent(),
              ),
              _section(
                title: 'Dokumen Aset',
                icon: Icons.folder_copy_outlined,
                child: _documentSectionContent(),
              ),
              const SizedBox(height: 2),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F9447),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: loading ? null : _save,
                  icon: loading
                      ? const SizedBox.shrink()
                      : Icon(isEdit ? Icons.save_outlined : Icons.check_circle_outline),
                  label: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isEdit ? 'Simpan Perubahan' : 'Simpan Aset',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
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