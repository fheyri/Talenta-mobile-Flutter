import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_fonts.dart';
import 'login_screen.dart';
import 'role_selection_screen.dart';

/// Layar 1: Onboarding / Masuk & Mulai TALENTA
/// - Latar belakang putih bersih (#FFFFFF) mengikuti SafeArea perangkat pengguna (tanpa notch/indicator iOS palsu).
/// - Logo horizontal TALENTA berwarna hitam dengan aksen kuning-oranye.
/// - Ilustrasi kolase talenta, ikon karier, dan badge "+200k" di bagian tengah.
/// - Headline tebal 2 baris: "Temukan Peluang\nKariermu Mulai Hari Ini."
/// - Dua tombol aksi dengan sudut membulat (radius 14):
///   1. "Mulai" (Biru tua royal #031A88, teks putih tebal) -> menuju RoleSelectionScreen.
///   2. "Saya Sudah Memiliki Akun" (Abu-abu muda #EAEAEA, teks hitam) -> menuju LoginScreen.
/// - Footer copyright: "© 2026 TALENTA BKK OS. Seluruh hak cipta dilindungi."
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _logoFade;
  late final Animation<double> _collageFade;
  late final Animation<Offset> _collageSlide;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  bool _isPrimaryPressed = false;
  bool _isSecondaryPressed = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _collageFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.15, 0.70, curve: Curves.easeOutCubic),
    );
    _collageSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.15, 0.70, curve: Curves.easeOutQuart),
      ),
    );

    _contentFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 1.0, curve: Curves.easeOutQuart),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = screenWidth < 360 ? 24.0 : 34.0;
    final headlineSize = screenWidth < 360 ? 20.0 : 22.5;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          minimum: const EdgeInsets.only(top: 12, bottom: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compactHeight = constraints.maxHeight < 600;
              final collageWidget = SlideTransition(
                position: _collageSlide,
                child: FadeTransition(
                  opacity: _collageFade,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Center(
                      child: Container(
                        constraints: BoxConstraints(
                          maxHeight: compactHeight ? 220 : double.infinity,
                        ),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFF8FAFF),
                              Color(0xFFEEF4FF),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'assets/images/onboarding_collage.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );

              final bottomContent = SlideTransition(
                position: _contentSlide,
                child: FadeTransition(
                  opacity: _contentFade,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Temukan Peluang\nKariermu Mulai Hari Ini.',
                          textAlign: TextAlign.center,
                          style: AppFonts.poppins(
                            fontSize: headlineSize,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                            height: 1.32,
                            letterSpacing: -0.3,
                          ),
                        ),

                        SizedBox(height: compactHeight ? 18 : 26),

                        // Tombol 1: "Mulai" (Biru Tua Royal #031A88)
                        GestureDetector(
                          onTapDown: (_) => setState(() => _isPrimaryPressed = true),
                          onTapUp: (_) => setState(() => _isPrimaryPressed = false),
                          onTapCancel: () => setState(() => _isPrimaryPressed = false),
                          child: AnimatedScale(
                            scale: _isPrimaryPressed ? 0.98 : 1.0,
                            duration: const Duration(milliseconds: 120),
                            child: SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RoleSelectionScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF031A88),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Mulai',
                                  style: AppFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Tombol 2: "Saya Sudah Memiliki Akun" (Abu-abu Muda #EAEAEA)
                        GestureDetector(
                          onTapDown: (_) => setState(() => _isSecondaryPressed = true),
                          onTapUp: (_) => setState(() => _isSecondaryPressed = false),
                          onTapCancel: () => setState(() => _isSecondaryPressed = false),
                          child: AnimatedScale(
                            scale: _isSecondaryPressed ? 0.98 : 1.0,
                            duration: const Duration(milliseconds: 120),
                            child: SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFEAEAEA),
                                  foregroundColor: const Color(0xFF111111),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Saya Sudah Memiliki Akun',
                                  style: AppFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF111111),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: compactHeight ? 20 : 32),

                        // Footer Hak Cipta
                        Text(
                          '© 2026 TALENTA BKK OS. Seluruh hak cipta dilindungi.',
                          textAlign: TextAlign.center,
                          style: AppFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF6E7582),
                          ),
                        ),

                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              );

              final headerLogo = FadeTransition(
                opacity: _logoFade,
                child: Center(
                  child: Image.asset(
                    'assets/images/talenta_logo_black.png',
                    height: 40,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              );

              if (compactHeight) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        headerLogo,
                        collageWidget,
                        bottomContent,
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  headerLogo,
                  const SizedBox(height: 6),
                  Expanded(child: collageWidget),
                  bottomContent,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

