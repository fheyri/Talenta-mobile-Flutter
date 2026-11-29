import 'package:flutter/material.dart';

import '../../../pages/alumni/alumni_main_page.dart';

/// Entry screen untuk role Alumni yang langsung menampilkan AlumniMainPage
/// dengan 5 tab lengkap sesuai desain Figma (Beranda, Lowongan, Perusahaan, Tes Psikotes, Profil).
class AlumniMainScreen extends StatelessWidget {
  const AlumniMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlumniMainPage();
  }
}
