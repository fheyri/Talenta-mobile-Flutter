import 'package:flutter/material.dart';

import '../../core/app_fonts.dart';
import '../siswa/dashboard/dashboard_page.dart';
import '../siswa/peluang/peluang_page.dart';
import '../siswa/perusahaan/perusahaan_page.dart';
import '../siswa/profil/profil_page.dart';
import '../siswa/tes_psikologi/tes_psikologi_page.dart';

/// Halaman Utama TALENTA untuk Role Alumni
/// Mengimplementasikan 5 Tab Navigasi sesuai desain Figma (Portrait 440dp):
/// 1. Beranda: Rekomendasi lowongan kerja, lokasi, search bar, & filter kategori
/// 2. Lowongan: Jelajahi peluang karir lengkap & detail lowongan
/// 3. Perusahaan: Direktori perusahaan mitra & detail perusahaan
/// 4. Tes Psikotes: Modul evaluasi psikologi & pengembangan diri
/// 5. Profil: Data profil alumni, keahlian, riwayat, & jejak karir
class AlumniMainPage extends StatefulWidget {
  const AlumniMainPage({super.key});

  @override
  State<AlumniMainPage> createState() => _AlumniMainPageState();
}

class _AlumniMainPageState extends State<AlumniMainPage> {
  int _currentIndex = 0;

  void _setTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardPage(
        onNavigateToTab: _setTab,
        isActive: _currentIndex == 0,
      ),
      PeluangPage(onBackToHome: () => _setTab(0)),
      PerusahaanPage(onBackToHome: () => _setTab(0)),
      const TesPsikologiPage(),
      const ProfilPage(),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// Bottom Navigation Bar (5 tab persis sesuai desain Figma)
  Widget _buildBottomNavigationBar() {
    const items = <_NavTabItem>[
      _NavTabItem(
        icon: Icons.home_outlined,
        label: 'Beranda',
      ),
      _NavTabItem(
        icon: Icons.explore_outlined,
        label: 'Lowongan',
      ),
      _NavTabItem(
        icon: Icons.business_outlined,
        label: 'Perusahaan',
      ),
      _NavTabItem(
        icon: Icons.assignment_turned_in_outlined,
        label: 'Tes Psikotes',
      ),
      _NavTabItem(
        icon: Icons.account_circle_outlined,
        label: 'Profil',
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFE5E5E5),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = _currentIndex == index;
              final color = isSelected
                  ? const Color(0xFF0B1F9E)
                  : const Color(0xFF8A8A8A);

              return Expanded(
                child: InkWell(
                  onTap: () => _setTab(index),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 28,
                        color: color,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.label,
                        style: AppFonts.inter(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w500 : FontWeight.w400,
                          color: color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem {
  final IconData icon;
  final String label;

  const _NavTabItem({
    required this.icon,
    required this.label,
  });
}

