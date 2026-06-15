import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _showInfoDialog({
    required BuildContext context,
    required IconData icon,
    required String title,
    required List<String> paragraphs,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5EC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: const Color(0xFF2F9447),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ...paragraphs.map(
                  (text) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      text,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        height: 1.65,
                        color: const Color(0xFF374151),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(
                      'Tutup',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2F9447),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTentangAplikasi(BuildContext context) {
    _showInfoDialog(
      context: context,
      icon: Icons.info_outline_rounded,
      title: 'Tentang Aplikasi',
      paragraphs: const [
        'SmartGeoKAI adalah aplikasi untuk membantu pendataan dan pengelolaan aset tanah dan bangunan PT KAI Daop 6 Yogyakarta.',
        'Melalui aplikasi ini, data aset bisa ditampilkan di peta, dicari, difilter, lalu dilihat detailnya dengan lebih mudah. Petugas juga bisa menambahkan dan memperbarui data aset langsung dari lapangan.',
        'Tujuan utama SmartGeoKAI adalah membuat pengelolaan aset jadi lebih rapi, lebih cepat, dan lebih mudah dipantau.',
      ],
    );
  }

  void _showBantuan(BuildContext context) {
    _showInfoDialog(
      context: context,
      icon: Icons.help_outline_rounded,
      title: 'Bantuan',
      paragraphs: const [
        'Cara Penggunaan:\n1. Gunakan tombol tambah untuk menambahkan aset baru.\n2. Gunakan filter untuk menyaring aset berdasarkan wilayah, jenis, dan status.\n3. Klik marker pada peta untuk melihat detail aset.\n4. Gunakan menu daftar aset untuk melihat seluruh data aset.\n5. Gunakan refresh untuk memperbarui data dan menampilkan ulang lokasi aset.',
      ],
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5EC),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF2F9447),
                size: 25,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF9CA3AF),
              size: 26,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.80,
      child: Drawer(
        backgroundColor: const Color(0xFFF4F6F5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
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
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.map_rounded,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'SmartGeoKAI',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sistem Manajemen Aset Tanah dan Bangunan',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFE8F5EC),
                          height: 1.45,
                        ),
                      ),
                      Text(
                        'PT KAI Daop 6 Yogyakarta',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFE8F5EC),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Column(
                      children: [
                        _menuTile(
                          icon: Icons.info_outline_rounded,
                          title: 'Tentang Aplikasi',
                          onTap: () {
                            Navigator.pop(context);
                            Future.delayed(const Duration(milliseconds: 180), () {
                              _showTentangAplikasi(context);
                            });
                          },
                        ),
                        Divider(
                          color: Colors.grey.withValues(alpha: 0.20),
                          thickness: 1,
                        ),
                        _menuTile(
                          icon: Icons.help_outline_rounded,
                          title: 'Bantuan',
                          onTap: () {
                            Navigator.pop(context);
                            Future.delayed(const Duration(milliseconds: 180), () {
                              _showBantuan(context);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '© 2026 SmartGeoKAI',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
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