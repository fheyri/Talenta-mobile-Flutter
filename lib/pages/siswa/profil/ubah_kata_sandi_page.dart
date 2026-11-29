import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';
import '../../../screens/auth/forgot_password_screen.dart';

/// Halaman "Ubah Kata Sandi" (Menu Akun pada Profil Siswa)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class UbahKataSandiPage extends StatefulWidget {
  final VoidCallback? onBack;

  const UbahKataSandiPage({
    super.key,
    this.onBack,
  });

  @override
  State<UbahKataSandiPage> createState() => _UbahKataSandiPageState();
}

class _UbahKataSandiPageState extends State<UbahKataSandiPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _oldPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final oldPass = _oldPasswordCtrl.text.trim();
    final newPass = _newPasswordCtrl.text.trim();
    final confirmPass = _confirmPasswordCtrl.text.trim();

    if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Semua field kata sandi harus diisi', style: AppFonts.inter()),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (newPass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kata sandi baru minimal 6 karakter', style: AppFonts.inter()),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (newPass != confirmPass) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Konfirmasi kata sandi tidak cocok', style: AppFonts.inter()),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Kata sandi berhasil diperbarui!',
          style: AppFonts.inter(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF0A2090),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).pop();
    }
  }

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
                                if (widget.onBack != null) {
                                  widget.onBack!();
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
                              'Ubah Kata Sandi',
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

                      // Form Body Scrollable
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 18),

                                // 1. Kata Sandi Lama
                                _buildPasswordField(
                                  label: 'Kata Sandi Lama',
                                  controller: _oldPasswordCtrl,
                                  obscureText: _obscureOld,
                                  onToggleObscure: () {
                                    setState(() => _obscureOld = !_obscureOld);
                                  },
                                ),

                                const SizedBox(height: 18),

                                // 2. Kata Sandi Baru
                                _buildPasswordField(
                                  label: 'Kata Sandi Baru',
                                  controller: _newPasswordCtrl,
                                  obscureText: _obscureNew,
                                  onToggleObscure: () {
                                    setState(() => _obscureNew = !_obscureNew);
                                  },
                                ),

                                const SizedBox(height: 18),

                                // 3. Konfirmasi Kata Sandi Baru
                                _buildPasswordField(
                                  label: 'Konfirmasi Kata Sandi Baru',
                                  controller: _confirmPasswordCtrl,
                                  obscureText: _obscureConfirm,
                                  onToggleObscure: () {
                                    setState(() => _obscureConfirm = !_obscureConfirm);
                                  },
                                ),

                                const SizedBox(height: 32),

                                // Tombol "Simpan" Pill Navy Solid
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _handleSave,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0A2090),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.4,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : Text(
                                            'Simpan',
                                            style: AppFonts.inter(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Link Footer: Lupa Kata Sandi? Reset Kata Sandi
                                Center(
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const ForgotPasswordScreen(),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(6),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Lupa Kata Sandi? ',
                                            style: AppFonts.inter(
                                              fontSize: 13.5,
                                              color: const Color(0xFF4B5563),
                                            ),
                                          ),
                                          Text(
                                            'Reset Kata Sandi',
                                            style: AppFonts.inter(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF2563EB),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 40),
                              ],
                            ),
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

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleObscure,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.inter(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          style: AppFonts.inter(
            fontSize: 14,
            color: const Color(0xFF111827),
          ),
          decoration: InputDecoration(
            hintText: '.....',
            hintStyle: AppFonts.inter(
              fontSize: 14,
              color: const Color(0xFF9CA3AF),
              letterSpacing: 2,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: const Color(0xFF9CA3AF),
                size: 20,
              ),
              onPressed: onToggleObscure,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF0A2090), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

