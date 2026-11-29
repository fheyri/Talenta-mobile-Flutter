import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_config.dart';
import '../../core/app_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/server_config_dialog.dart';
import '../login_screen.dart';
import '../role_selection_screen.dart';
import 'alumni_profile_setup_screen.dart';
import 'student_profile_setup_screen.dart';

/// Layar 3: Daftar (Sesuai desain terbaru)
/// - Header biru gradasi (#09257A -> #184ACA -> #468BF6) dengan 2 lingkaran dekoratif di kanan atas.
/// - Panah kembali putih di kiri atas, judul besar "Daftar", subjudul "Daftar Sekarang".
/// - Kartu putih melengkung di bagian atas (radius 28 dp).
/// - 4 kolom input (Nama Lengkap, E-mail, Kata Sandi, Konfirmasi Sandi) dengan tinggi 48 dp & radius 12 dp.
/// - Tombol "Daftar" berwarna biru tua royal (#041B89) dengan sudut membulat (radius 14 dp).
/// - Teks bawah "Sudah Memiliki Akun? Masuk Sekarang" dan home indicator hitam di bagian paling bawah.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.role = 'siswa'});

  final String role;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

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
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<AuthProvider>().register(
            name: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
            role: widget.role,
          );

      if (mounted) {
        final roleLower = widget.role.toLowerCase();
        if (roleLower == 'siswa') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const StudentProfileSetupScreen(),
            ),
          );
        } else if (roleLower == 'alumni') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const AlumniProfileSetupScreen(),
            ),
          );
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    } on ApiException catch (e) {
      // Jangan pernah lanjut ke halaman berikutnya kalau pendaftaran gagal:
      // akun harus benar-benar tersimpan di server (database).
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _validateName(String? v) {
    if ((v ?? '').trim().isEmpty) return 'Nama Lengkap wajib diisi';
    return null;
  }

  String? _validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'E-mail wajib diisi';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Format e-mail tidak valid';
  }

  String? _validatePassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'Kata Sandi wajib diisi';
    if (value.length < 8) return 'Kata Sandi minimal 8 karakter';
    return null;
  }

  String? _validateConfirm(String? v) {
    if ((v ?? '').isEmpty) return 'Konfirmasi Sandi wajib diisi';
    if (v != _password.text) return 'Konfirmasi Sandi tidak cocok';
    return null;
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
                    // Header Biru Gradasi dengan 2 Lingkaran Dekoratif di Kanan Atas
                    _Header(
                      title: 'Daftar',
                      subtitle: 'Daftar Sekarang',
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

                    // Kartu Putih dengan Sudut Atas Melengkung 28 dp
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
                            padding: const EdgeInsets.fromLTRB(32, 34, 32, 16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Field 1: Nama Lengkap
                                  _FormField(
                                    label: 'Nama Lengkap',
                                    controller: _name,
                                    hint: 'admin',
                                    enabled: !_loading,
                                    validator: _validateName,
                                    textInputAction: TextInputAction.next,
                                  ),

                                  const SizedBox(height: 18),

                                  // Field 2: E-mail
                                  _FormField(
                                    label: 'E-mail',
                                    controller: _email,
                                    hint: 'admin@talenta.id',
                                    enabled: !_loading,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: _validateEmail,
                                    textInputAction: TextInputAction.next,
                                  ),

                                  const SizedBox(height: 18),

                                  // Field 3: Kata Sandi (TANPA ikon mata sesuai desain)
                                  _FormField(
                                    label: 'Kata Sandi',
                                    controller: _password,
                                    hint: 'admin123',
                                    enabled: !_loading,
                                    obscureText: true,
                                    validator: _validatePassword,
                                    textInputAction: TextInputAction.next,
                                  ),

                                  const SizedBox(height: 18),

                                  // Field 4: Konfirmasi Sandi (TANPA ikon mata sesuai desain)
                                  _FormField(
                                    label: 'Konfirmasi Sandi',
                                    controller: _confirmPassword,
                                    hint: 'admin123',
                                    enabled: !_loading,
                                    obscureText: true,
                                    validator: _validateConfirm,
                                    textInputAction: TextInputAction.done,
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

                                  const SizedBox(height: 40),

                                  // Tombol "Daftar" (Biru Tua Royal #0A2090, tinggi 50 dp, radius 14 dp)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: SizedBox(
                                      height: 50,
                                      child: ElevatedButton(
                                        onPressed: _loading ? null : _submit,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.royalNavy,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                        ),
                                        child: _loading
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2.2,
                                                      color: Colors.white,
                                                    ),
                                              )
                                            : Text(
                                                'Daftar',
                                                style: AppFonts.poppins(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 24),

                                  // "Sudah Memiliki Akun? Masuk Sekarang"
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      Text(
                                        'Sudah Memiliki Akun? ',
                                        style: AppFonts.inter(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF555B66),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const LoginScreen(),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          'Masuk Sekarang',
                                          style: AppFonts.inter(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.royalNavy,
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
          // Lingkaran dekoratif atas (assets/images/header_circle_top.png)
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

          // Lingkaran dekoratif kanan (assets/images/header_circle_right.png)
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

          // Panah kembali dan Judul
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
                    padding: const EdgeInsets.only(left: 14),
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

class _FormField extends StatelessWidget {
  const _FormField({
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
              vertical: 14,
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
                color: AppColors.royalNavy,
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

