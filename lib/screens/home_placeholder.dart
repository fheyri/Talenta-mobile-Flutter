import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../pages/alumni/alumni_main_page.dart';
import '../pages/siswa/siswa_main_page.dart';
import '../providers/auth_provider.dart';
import 'alumni/dashboard/alumni_main_screen.dart';
import 'auth/alumni_profile_setup_screen.dart';
import 'auth/student_profile_setup_screen.dart';

/// Halaman setelah login/registrasi berhasil.
/// Jika user adalah siswa/alumni dan profil belum lengkap, tampilkan layar pelengkapan profil.
class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final role = user?.role.toLowerCase();

    if (role == 'siswa') {
      if (!user!.isProfileComplete) {
        return const StudentProfileSetupScreen();
      }
      return const SiswaMainPage();
    }

    if (role == 'alumni') {
      if (!user!.isProfileComplete) {
        return const AlumniProfileSetupScreen();
      }
      return const AlumniMainPage();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TALENTA'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${user?.name ?? '-'}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text('Peran: ${user?.role ?? '-'}'),
            Text('E-mail: ${user?.email ?? '-'}'),
            Text('Saldo token: ${user?.tokenBalance ?? 0}'),
            const SizedBox(height: 24),
            const Text('Login berhasil.'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SiswaMainPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.dashboard_rounded),
                label: const Text('Buka Dashboard Siswa (Figma)'),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: () => context.read<AuthProvider>().logout(),
                child: const Text('Keluar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
