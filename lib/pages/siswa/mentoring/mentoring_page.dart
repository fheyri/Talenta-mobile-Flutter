import 'package:flutter/material.dart';

import '../../../core/app_fonts.dart';
import '../../../core/app_theme.dart';

class MentoringPage extends StatelessWidget {
  const MentoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Perusahaan',
          style: AppFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: AppColors.textDark,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: Text(
          'Daftar Perusahaan Mitra TALENTA',
          style: AppFonts.inter(
            fontSize: 16,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
