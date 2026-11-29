import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';

/// Halaman "Tentang TALENTA" (Menu Bantuan pada Profil Siswa)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class TentangTalentaPage extends StatelessWidget {
  final VoidCallback? onBack;

  const TentangTalentaPage({
    super.key,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
              children: [
                // 1. Soft Blue Gradient di bagian atas
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 200,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFE5F0FF),
                          Color(0xFFF2F7FE),
                          Colors.white,
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Konten Halaman
                SafeArea(
                  child: Column(
                    children: [
                      // Header App Bar (Tombol Kembali di Kiri, Judul di Tengah)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Tombol Kembali
                            InkWell(
                              onTap: () {
                                if (onBack != null) {
                                  onBack!();
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.chevron_left_rounded,
                                  color: Color(0xFF0A2090),
                                  size: 26,
                                ),
                              ),
                            ),

                            // Judul App Bar
                            Text(
                              'Tentang TALENTA',
                              style: AppFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0A2090),
                              ),
                            ),

                            // Penyeimbang kanan
                            const SizedBox(width: 40),
                          ],
                        ),
                      ),

                      // Konten Scrollable
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 12),

                              // ================= LOGO & IDENTITAS BRAND =================
                              Center(
                                child: Column(
                                  children: [
                                    // Kotak Rounded Logo
                                    Container(
                                      width: 76,
                                      height: 76,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.03),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Image.asset(
                                        'assets/images/logo.png',
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => const Center(
                                          child: Icon(
                                            Icons.school_rounded,
                                            size: 40,
                                            color: Color(0xFF0A2090),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    // Nama Aplikasi "TALENTA"
                                    Text(
                                      'TALENTA',
                                      style: AppFonts.inter(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.8,
                                        color: const Color(0xFF0A2090),
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    // Subjudul Aplikasi
                                    Text(
                                      'Sistem Informasi Pengembangan Karier Siswa dan Alumni',
                                      style: AppFonts.inter(
                                        fontSize: 12.5,
                                        color: const Color(0xFF1F2937),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),

                                    const SizedBox(height: 10),

                                    // Pill Badge Versi
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDBEAFE),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Versi 1.0.0',
                                        style: AppFonts.inter(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF1E40AF),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 24),
                              const Divider(height: 1, color: Color(0xFFE5E7EB), thickness: 1),
                              const SizedBox(height: 22),

                              // ================= SECTION: Tentang Platform =================
                              Text(
                                'Tentang Platform',
                                style: AppFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'TALENTA Merupakan platform pengembangan karier yang dirancang untuk membantu siswa mempersiapkan diri mamsuki dunia kerja serta membantu alumni mengembangkan perjalanan karier mereka melalui satu sistem terpusat dan terintegrasi',
                                style: AppFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF374151),
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 24),

                              // ================= SECTION: Tujuan TALENTA =================
                              Text(
                                'Tujuan TALENTA',
                                style: AppFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Item 1: Mempersiapkan Siswa
                              _buildTujuanItem(
                                icon: Icons.adjust_rounded,
                                title: 'Mempersiapkan Siswa',
                                description: 'Mendukung pengembangan kompetensi, eksplorasi peluang dan evaluasi kesiapan kerja',
                              ),

                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(height: 1, color: Color(0xFFE5E7EB), thickness: 1),
                              ),

                              // Item 2: Mendukung Perkembangan Alumni
                              _buildTujuanItem(
                                icon: Icons.trending_up_rounded,
                                title: 'Mendukung Perkembangan Alumni',
                                description: 'Membantu alumni menemukan peluang karier dan memperbarui informasi karier alumni.',
                              ),

                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(height: 1, color: Color(0xFFE5E7EB), thickness: 1),
                              ),

                              // Item 3: Mendukung Layanan BKK
                              _buildTujuanItem(
                                icon: Icons.account_balance_outlined,
                                title: 'Mendukung Layanan BKK',
                                description: 'Menyediakan informasi yang lebih terstruktur untuk pengelolaan peluang dan pemantauan karier siswa serta alumni.',
                              ),

                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(height: 1, color: Color(0xFFE5E7EB), thickness: 1),
                              ),

                              const SizedBox(height: 18),

                              // Footer Note
                              Center(
                                child: Text(
                                  'Aplikasi ini dikembangkan sebagai proyek akhir sistem informasi\nkarier siswa dan alumni',
                                  style: AppFonts.inter(
                                    fontSize: 11.5,
                                    color: const Color(0xFF6B7280),
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),

                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget _buildTujuanItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 26,
          color: const Color(0xFF0A2090),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppFonts.inter(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0A2090),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: AppFonts.inter(
                  fontSize: 12.5,
                  color: const Color(0xFF4B5563),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

