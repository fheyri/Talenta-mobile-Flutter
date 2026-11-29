import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../core/app_config.dart';
import '../core/app_fonts.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_exception.dart';
import '../widgets/server_config_dialog.dart';
import 'auth/forgot_password_screen.dart';
import 'role_selection_screen.dart';

/// Layar 4: Masuk (Sesuai desain terbaru)
/// - Header ~30% tinggi layar dengan gradasi diagonal dari biru tua (#0A1F8F) di kiri bawah
///   ke biru cerah (#3B8CEB) di kanan atas.
/// - Dua lingkaran besar semi-transparan di pojok kanan atas, saling tumpang tindih.
/// - Panah kembali putih di pojok kiri atas, judul besar "Masuk" & subjudul "Masuk Sekarang".
/// - Panel putih dengan sudut atas membulat besar yang menimpa bagian bawah header.
/// - Input "E-mail / Nama" (admin@gmail.com) & "Kata Sandi" (admin123) tanpa ikon mata.
/// - Tombol utama "Masuk" (#0A2090, teks putih bold).
/// - Tombol sekunder "Lupa Kata Sandi" (latar putih, border abu-abu muda, teks biru #1F4FE0 bold).
/// - Pemisah "Atau", tombol "Lanjutkan dengan Google" & "Lanjutkan dengan E-mail" (#DDDDDD, teks biru tua #0A2090 bold).
/// - Teks bawah "Belum Memiliki Akun? Daftar Sekarang" dan home indicator hitam tipis di bawah.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _cardAnimController;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cardAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _cardFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardAnimController, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _cardAnimController, curve: Curves.easeOutQuart),
    );
    _cardAnimController.forward();
  }

  @override
  void dispose() {
    _cardAnimController.dispose();
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$feature belum tersedia.')),
      );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final input = _loginController.text.trim();

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<AuthProvider>().login(
            input,
            _passwordController.text,
          );

      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Header Gradasi Diagonal (#0A1F8F -> #3B8CEB) dengan 2 Lingkaran Semi-Transparan
                    _Header(
                      title: 'Masuk',
                      subtitle: 'Masuk Sekarang',
                      onBack: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const RoleSelectionScreen(),
                            ),
                          );
                        }
                      },
                    ),

                    // Kartu Form Putih dengan Sudut Atas Membulat Besar
                    SlideTransition(
                      position: _cardSlide,
                      child: FadeTransition(
                        opacity: _cardFade,
                        child: Transform.translate(
                          offset: const Offset(0, -28),
                          child: Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(28),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Field 1: E-mail / Nama
                                  _LoginField(
                                    label: 'E-mail / Nama',
                                    controller: _loginController,
                                    hint: 'admin@gmail.com',
                                    enabled: !_loading,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) {
                                      if ((v ?? '').trim().isEmpty) {
                                        return 'E-mail / Nama wajib diisi';
                                      }
                                      return null;
                                    },
                                  ),

                                  const SizedBox(height: 18),

                                  // Field 2: Kata Sandi (Tanpa ikon mata)
                                  _LoginField(
                                    label: 'Kata Sandi',
                                    controller: _passwordController,
                                    hint: 'admin123',
                                    enabled: !_loading,
                                    obscureText: true,
                                    textInputAction: TextInputAction.done,
                                    validator: (v) {
                                      if ((v ?? '').isEmpty) {
                                        return 'Kata Sandi wajib diisi';
                                      }
                                      return null;
                                    },
                                    onFieldSubmitted: (_) => _submit(),
                                  ),

                                  if (_error != null) ...[
                                    const SizedBox(height: 14),
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFDECEC),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: const Color(0xFFF3B9B9),
                                        ),
                                      ),
                                      child: Text(
                                        _error!,
                                        style: AppFonts.inter(
                                          fontSize: 12,
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ),
                                  ],

                                  const SizedBox(height: 24),

                                  // Tombol Utama: "Masuk" (#0A2090, teks putih bold, bentuk pill/rounded)
                                  SizedBox(
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: _loading ? null : _submit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.royalNavy,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: _loading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Text(
                                              'Masuk',
                                              style: AppFonts.poppins(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Tombol Sekunder: "Lupa Kata Sandi" (Latar putih, border abu-abu muda, teks biru #1F4FE0 bold)
                                  SizedBox(
                                    height: 50,
                                    child: OutlinedButton(
                                      onPressed: _loading
                                          ? null
                                          : () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const ForgotPasswordScreen(),
                                                ),
                                              );
                                            },
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        side: const BorderSide(
                                          color: Color(0xFFDCDCDC),
                                          width: 1,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: Text(
                                        'Lupa Kata Sandi',
                                        style: AppFonts.poppins(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1F4FE0),
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 22),

                                  // Pemisah "Atau"
                                  Center(
                                    child: Text(
                                      'Atau',
                                      style: AppFonts.inter(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF555B66),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 22),

                                  // Tombol "Lanjutkan dengan Google" (#DDDDDD, logo Google berwarna, teks biru tua #0A2090 bold)
                                  SizedBox(
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: _loading
                                          ? null
                                          : () => _showComingSoon(
                                                'Lanjutkan dengan Google',
                                              ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFDDDDDD),
                                        foregroundColor: const Color(0xFF0A2090),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/google.svg',
                                            width: 20,
                                            height: 20,
                                            placeholderBuilder: (_) => const Icon(
                                              Icons.g_mobiledata,
                                              color: Color(0xFF0A2090),
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Flexible(
                                            child: Text(
                                              'Lanjutkan dengan Google',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppFonts.poppins(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF0A2090),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 14),

                                  // Tombol "Lanjutkan dengan E-mail" (#DDDDDD, ikon amplop outline biru tua, teks #0A2090 bold)
                                  SizedBox(
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: _loading
                                          ? null
                                          : () => _showComingSoon(
                                                'Lanjutkan dengan E-mail',
                                              ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFDDDDDD),
                                        foregroundColor: const Color(0xFF0A2090),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.mail_outline_rounded,
                                            color: Color(0xFF0A2090),
                                            size: 21,
                                          ),
                                          const SizedBox(width: 10),
                                          Flexible(
                                            child: Text(
                                              'Lanjutkan dengan E-mail',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppFonts.poppins(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF0A2090),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 24),

                                  // "Belum Memiliki Akun? Daftar Sekarang"
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      Text(
                                        'Belum Memiliki Akun? ',
                                        style: AppFonts.inter(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF555B66),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const RoleSelectionScreen(),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          'Daftar Sekarang',
                                          style: AppFonts.inter(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0A2090),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Center(
                                    child: TextButton.icon(
                                      onPressed: _loading
                                          ? null
                                          : () async {
                                              final updated =
                                                  await showServerConfigDialog(
                                                context,
                                              );
                                              if (updated && mounted) {
                                                setState(() => _error = null);
                                              }
                                            },
                                      icon: const Icon(
                                        Icons.dns_outlined,
                                        size: 15,
                                        color: Color(0xFF64748B),
                                      ),
                                      label: Text(
                                        'Server: ${Uri.tryParse(AppConfig.baseUrl)?.host ?? AppConfig.baseUrl} • Ubah IP',
                                        style: AppFonts.inter(
                                          fontSize: 11.5,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: MediaQuery.paddingOf(context).bottom + 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.sizeOf(context).height;
    final topPad = MediaQuery.paddingOf(context).top;
    final headerH = (screenH * 0.25).clamp(185.0, 240.0) + topPad;

    return Container(
      width: double.infinity,
      height: headerH,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            AppColors.authGradientStart,
            AppColors.authGradientMid,
            AppColors.authGradientEnd,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Lingkaran besar semi-transparan atas
          Positioned(
            top: 0,
            right: 26,
            child: Opacity(
              opacity: 0.35,
              child: Image.asset(
                'assets/images/header_circle_top.png',
                width: 122,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),

          // Lingkaran besar semi-transparan kanan
          Positioned(
            top: 0,
            right: 0,
            child: Opacity(
              opacity: 0.38,
              child: Image.asset(
                'assets/images/header_circle_right.png',
                width: 98,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),

          // Tombol kembali dan Judul "Masuk" / "Masuk Sekarang"
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: onBack,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppFonts.poppins(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.15,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.label,
    required this.controller,
    required this.hint,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool enabled;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF555B66),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          validator: validator,
          onFieldSubmitted: onFieldSubmitted,
          style: AppFonts.inter(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E293B),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF94A3B8),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 13.5,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFBDBDBD),
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFBDBDBD),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF0A2090),
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

