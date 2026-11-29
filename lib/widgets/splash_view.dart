import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Desain Splash Screen Aplikasi Mobile TALENTA (Responsif mengikuti layar perangkat pengguna)
/// - Latar belakang: Gradasi vertikal mulus dari biru tua royal (#0A1F8F) di atas,
///   biru sedang (#5A75C6) di 65% tinggi layar, hingga putih keabu-abuan (#F8F9FD) di bawah.
/// - Logo: Putih solid dengan aksen segitiga kuning-oranye (#FFB52E) pada huruf A pertama,
///   diletakkan proporsional di tengah layar.
/// - Menggunakan status bar & navigation bar native perangkat pengguna (tanpa overlay iOS palsu).
class SplashView extends StatelessWidget {
  const SplashView({
    super.key,
    this.showLoader = false,
    this.showStatusBar = false,
  });

  /// Dipertahankan untuk kompatibilitas pemanggil lama.
  final bool showLoader;

  /// Parameter lama yang sudah dinonaktifkan (aplikasi selalu memakai status bar native HP).
  final bool showStatusBar;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoWidth = (screenWidth * 0.62).clamp(170.0, 260.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: const Color(0xFFF8F9FD),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0A1F8F), // Biru tua royal di bagian atas (0%)
                Color(0xFF5A75C6), // Biru sedang di sekitar 65% tinggi layar
                Color(0xFFF8F9FD), // Putih keabu-abuan di bagian paling bawah (100%)
              ],
              stops: [0.0, 0.65, 1.0],
            ),
          ),
          child: SafeArea(
            child: Align(
              alignment: const Alignment(0.0, -0.08),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Image.asset(
                  'assets/images/splash_logo_white.png',
                  width: logoWidth,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

