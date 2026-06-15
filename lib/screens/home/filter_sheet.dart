import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/asset_provider.dart';
import '../../providers/auth_provider.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  @override
  Widget build(BuildContext context) {
    final assetProvider = context.watch<AssetProvider>();
    final token = context.read<AuthProvider>().token!;

    Widget label(String text) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
        ),
      );
    }

    InputDecoration inputDecoration(String hint, IconData icon) {
      return InputDecoration(
        hintText: hint,
        prefixIcon: Icon(
          icon,
          size: 20,
          color: const Color(0xFF6B7280),
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAF9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        hintStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: const Color(0xFF9CA3AF),
        ),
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
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF4F6F5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5EC),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: Color(0xFF2F9447),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Filter Aset',
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Pilih kriteria data aset',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      label('Provinsi'),
                      DropdownButtonFormField<int?>(
                        value: assetProvider.selectedProvinceId,
                        isExpanded: true,
                        decoration: inputDecoration(
                          'Semua Provinsi',
                          Icons.location_city_outlined,
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Semua Provinsi'),
                          ),
                          ...assetProvider.provinces.map(
                            (e) => DropdownMenuItem<int?>(
                              value: e.id,
                              child: Text(e.name),
                            ),
                          ),
                        ],
                        onChanged: (val) async {
                          assetProvider.selectedProvinceId = val;
                          assetProvider.selectedRegencyId = null;
                          assetProvider.selectedDistrictId = null;
                          assetProvider.regencies = [];
                          assetProvider.districts = [];

                          if (val != null) {
                            await assetProvider.loadRegencies(token, val);
                          }

                          if (mounted) setState(() {});
                        },
                      ),

                      const SizedBox(height: 14),

                      label('Kota/Kabupaten'),
                      DropdownButtonFormField<int?>(
                        value: assetProvider.selectedRegencyId,
                        isExpanded: true,
                        decoration: inputDecoration(
                          'Semua Kota/Kabupaten',
                          Icons.apartment_rounded,
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Semua Kota/Kabupaten'),
                          ),
                          ...assetProvider.regencies.map(
                            (e) => DropdownMenuItem<int?>(
                              value: e.id,
                              child: Text(e.name),
                            ),
                          ),
                        ],
                        onChanged: (val) async {
                          assetProvider.selectedRegencyId = val;
                          assetProvider.selectedDistrictId = null;
                          assetProvider.districts = [];

                          if (val != null) {
                            await assetProvider.loadDistricts(token, val);
                          }

                          if (mounted) setState(() {});
                        },
                      ),

                      const SizedBox(height: 14),

                      label('Kecamatan'),
                      DropdownButtonFormField<int?>(
                        value: assetProvider.selectedDistrictId,
                        isExpanded: true,
                        decoration: inputDecoration(
                          'Semua Kecamatan',
                          Icons.place_outlined,
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Semua Kecamatan'),
                          ),
                          ...assetProvider.districts.map(
                            (e) => DropdownMenuItem<int?>(
                              value: e.id,
                              child: Text(e.name),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          assetProvider.selectedDistrictId = val;
                          setState(() {});
                        },
                      ),

                      const SizedBox(height: 14),

                      label('Jenis Aset'),
                      DropdownButtonFormField<String?>(
                        value: assetProvider.selectedAssetType,
                        isExpanded: true,
                        decoration: inputDecoration(
                          'Semua Jenis Aset',
                          Icons.category_outlined,
                        ),
                        items: const [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Semua Jenis Aset'),
                          ),
                          DropdownMenuItem(
                            value: 'Tanah',
                            child: Text('Tanah'),
                          ),
                          DropdownMenuItem(
                            value: 'Bangunan',
                            child: Text('Bangunan'),
                          ),
                        ],
                        onChanged: (val) {
                          assetProvider.selectedAssetType = val;
                          setState(() {});
                        },
                      ),

                      const SizedBox(height: 14),

                      label('Status Aset'),
                      DropdownButtonFormField<String?>(
                        value: assetProvider.selectedStatus,
                        isExpanded: true,
                        decoration: inputDecoration(
                          'Semua Status',
                          Icons.verified_outlined,
                        ),
                        items: const [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Semua Status'),
                          ),
                          DropdownMenuItem(
                            value: 'Clear',
                            child: Text('Clear'),
                          ),
                          DropdownMenuItem(
                            value: 'Proses',
                            child: Text('Proses'),
                          ),
                          DropdownMenuItem(
                            value: 'Masalah',
                            child: Text('Masalah'),
                          ),
                        ],
                        onChanged: (val) {
                          assetProvider.selectedStatus = val;
                          setState(() {});
                        },
                      ),

                      const SizedBox(height: 22),

                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF3F4F6),
                                  foregroundColor: const Color(0xFF374151),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: () async {
                                  assetProvider.resetFilter();
                                  await assetProvider.loadAssets(
                                    token,
                                    page: 1,
                                    perPage: 1000,
                                  );

                                  if (!mounted) return;
                                  Navigator.pop(context);
                                },
                                child: Text(
                                  'Reset',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2F9447),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: () async {
                                  await assetProvider.loadAssets(
                                    token,
                                    page: 1,
                                    perPage: 1000,
                                  );

                                  if (!mounted) return;
                                  Navigator.pop(context);
                                },
                                child: Text(
                                  'Terapkan',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}