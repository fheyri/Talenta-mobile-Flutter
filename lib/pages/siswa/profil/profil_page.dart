import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../providers/auth_provider.dart';
import '../../alumni/profil/status_karier_page.dart';
import 'edit_profil_page.dart';
import 'disimpan_page.dart';
import 'keahlian_sertifikasi_page.dart';
import 'proyek_pkl_page.dart';
import 'pusat_bantuan_page.dart';
import 'riwayat_lamaran_page.dart';
import 'tentang_talenta_page.dart';
import 'ubah_kata_sandi_page.dart';

/// Halaman Profil Siswa / Pengguna (Tab 5 TALENTA)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class ProfilPage extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final Function(int)? onNavigateToTab;

  const ProfilPage({
    super.key,
    this.onBackToHome,
    this.onNavigateToTab,
  });

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool _isNotificationEnabled = true;

  void _showLogoutDialog(BuildContext context, AuthProvider? auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Keluar dari Akun?',
          style: AppFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin keluar dari sesi aplikasi TALENTA?',
          style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF4B5563), height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: AppFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth?.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Keluar',
              style: AppFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showFeatureNotice(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Membuka $title...',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0A2090),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider?>();
    final user = auth?.user;

    final displayName = (user?.name != null && user!.name.trim().isNotEmpty)
        ? user.name.trim()
        : 'El Razqa Chaeruzzaman';

    final initials = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    final jurusanText = (user?.jurusan != null && user!.jurusan!.trim().isNotEmpty)
        ? user.jurusan!.trim()
        : 'Sistem Informasi Jaringan dan Aplikasi';

    final kelasOrAngkatan = (user?.kelas != null && user!.kelas!.trim().isNotEmpty)
        ? 'Kelas ${user.kelas!.trim()}'
        : (user?.angkatan != null
            ? 'Angkatan ${user!.angkatan}'
            : 'Kelas XIII');

    final sekolahText = (user?.sekolah != null && user!.sekolah!.trim().isNotEmpty)
        ? user.sekolah!.trim()
        : 'SMK Negeri 1 Cibinong';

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
        body: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header Profil Terpusat: Avatar ER + Kamera + Nama + Sekolah + Tombol Edit Profil
                      Center(
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 92,
                                  height: 92,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE8F1FD),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initials.isNotEmpty ? initials : 'ER',
                                    style: AppFonts.inter(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2563EB),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const EditProfilPage(),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(15),
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0A2090),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2.5),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Nama Siswa
                            Text(
                              displayName,
                              style: AppFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF111827),
                              ),
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: 5),

                            if (user?.role.toLowerCase() == 'alumni') ...[
                              Text(
                                (user?.statusKarier != null && user!.statusKarier!.trim().isNotEmpty)
                                    ? user!.statusKarier!.trim().toUpperCase()
                                    : 'BEKERJA',
                                style: AppFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1E40AF),
                                  letterSpacing: 0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                (user?.bio != null && user!.bio!.trim().isNotEmpty)
                                    ? user!.bio!.trim()
                                    : 'UI/UX Designer | PT Solu Filantropi Teknologi',
                                style: AppFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E40AF),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ] else ...[
                              // Jurusan & Kelas (Untuk Siswa)
                              Text(
                                '$jurusanText | $kelasOrAngkatan',
                                style: AppFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E40AF),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                sekolahText,
                                style: AppFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E40AF),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],

                            const SizedBox(height: 14),

                            // Tombol Edit Profil Navy
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const EditProfilPage(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0A2090),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                'Edit Profil',
                                style: AppFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // 2. Card Kelengkapan Profil Kompetensi (75%)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Kelengkapan Profil Kompetensi',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.inter(
                                      fontSize: 11.5,
                                      color: const Color(0xFF6B7280),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '75%',
                                  style: AppFonts.inter(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2563EB),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: const LinearProgressIndicator(
                                value: 0.75,
                                minHeight: 6,
                                backgroundColor: Color(0xFFCBD5E1),
                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0A2090)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // 3. Section: "Karier" (Sesuai Figma: Status Karier, Keahlian & Sertifikasi, Proyek & PKL, Riwayat, Disimpan)
                      _buildSectionHeader('Karier'),
                      const SizedBox(height: 10),
                      if (user?.role.toLowerCase() == 'alumni') ...[
                        _buildMenuItemCard(
                          icon: Icons.business_center_outlined,
                          title: 'Status Karier',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const StatusKarierPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                      _buildMenuItemCard(
                        icon: Icons.featured_play_list_outlined,
                        title: 'Keahlian & Sertifikasi',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const KeahlianSertifikasiPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildMenuItemCard(
                        icon: Icons.check_box_outlined,
                        title: 'Proyek & PKL',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ProyekPklPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildMenuItemCard(
                        icon: Icons.history_rounded,
                        title: 'Riwayat',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RiwayatLamaranPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildMenuItemCard(
                        icon: Icons.bookmark_border_rounded,
                        title: 'Disimpan',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const DisimpanPage(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // 4. Section: "Akun"
                      _buildSectionHeader('Akun'),
                      const SizedBox(height: 10),
                      _buildMenuItemCard(
                        icon: Icons.contact_phone_outlined,
                        title: 'Email & Nomor Telepon',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const EditProfilPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildMenuItemCard(
                        icon: Icons.lock_outline_rounded,
                        title: 'Ubah Kata Sandi',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const UbahKataSandiPage(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // 5. Section: "Preferensi"
                      _buildSectionHeader('Preferensi'),
                      const SizedBox(height: 10),
                      _buildNotificationItemCard(),

                      const SizedBox(height: 20),

                      // 6. Section: "Bantuan"
                      _buildSectionHeader('Bantuan'),
                      const SizedBox(height: 10),
                      _buildMenuItemCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Pusat Bantuan',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PusatBantuanPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildMenuItemCard(
                        icon: Icons.help_outline_rounded,
                        title: 'Tentang TALENTA',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TentangTalentaPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),

                      // 7. Menu: "Keluar" (Warna Merah)
                      _buildLogoutItemCard(auth),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppFonts.inter(
        fontSize: 14.5,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF6B7280),
      ),
    );
  }

  /// Item Menu Standar (Rounded box border, icon box biru muda, chevron box)
  Widget _buildMenuItemCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        ),
        child: Row(
          children: [
            // Kotak Ikon Kiri
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF2563EB),
                size: 20,
              ),
            ),

            const SizedBox(width: 14),

            // Judul Menu
            Expanded(
              child: Text(
                title,
                style: AppFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
            ),

            // Kotak Chevron Kanan (Rounded Box Border)
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF2563EB),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Item Menu Notifikasi dengan Toggle Switch
  Widget _buildNotificationItemCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF2563EB),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Notifikasi',
              style: AppFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            ),
          ),
          Switch(
            value: _isNotificationEnabled,
            onChanged: (val) {
              setState(() => _isNotificationEnabled = val);
            },
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF0A2090),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFCBD5E1),
          ),
        ],
      ),
    );
  }

  /// Item Menu Keluar (Merah)
  Widget _buildLogoutItemCard(AuthProvider? auth) {
    return InkWell(
      onTap: () => _showLogoutDialog(context, auth),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFEE2E2), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Keluar',
                style: AppFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
