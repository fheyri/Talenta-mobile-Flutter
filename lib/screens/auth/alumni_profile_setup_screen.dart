import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_fonts.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../alumni/dashboard/alumni_main_screen.dart';
import '../login_screen.dart';

/// Halaman Profil Alumni (Pelengkapan Data Pribadi Setelah Registrasi)
/// Sesuai spesifikasi & desain referensi (konsisten dengan halaman Profil Siswa):
/// - Latar belakang putih polos (#FFFFFF).
/// - Tombol kembali berupa ikon panah kiri biru tua (#0A2090) di pojok kiri atas.
/// - Judul besar "Profil Alumni" rata kiri (#0A2090, bold).
/// - Subjudul "Lengkapi data pribadi berikut untuk melanjutkan" (abu-abu tua, regular).
/// - Form berurutan:
///   1. Status Karier (dropdown dengan ikon panah segitiga kecil abu-abu di kanan,
///      nilai terpilih "Bekerja"; pilihan lain: Kuliah, Wirausaha, Mencari Kerja)
///   2. Jurusan (dropdown dengan ikon panah segitiga yang sama,
///      nilai terpilih "SIJA (Sistem Informasi Jaringan dan Aplikasi)")
///   3. Angkatan Ke (input angka dengan stepper dua panah kecil atas-bawah abu-abu di kanan, nilai awal "1")
///   4. Nomor Telepon (input teks 1 baris)
///   5. Bio (textarea multi-baris)
/// - Tombol utama "Lanjutkan" (full width, biru tua #0A2090, teks putih bold, bentuk pill).
/// - Tombol sekunder "Lewati" (full width, latar putih, border abu-abu sangat muda, teks biru tua bold, bentuk pill).
/// - Teks bawah rata tengah: "Sudah Memiliki Akun? Masuk Sekarang".
/// - Home indicator iOS hitam tipis di bagian paling bawah.
class AlumniProfileSetupScreen extends StatefulWidget {
  const AlumniProfileSetupScreen({super.key});

  @override
  State<AlumniProfileSetupScreen> createState() =>
      _AlumniProfileSetupScreenState();
}

class _AlumniProfileSetupScreenState extends State<AlumniProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _angkatanController = TextEditingController(text: '1');
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();

  static const List<String> _statusKarierOptions = [
    'Bekerja',
    'Kuliah',
    'Wirausaha',
    'Mencari Kerja',
  ];

  static const List<String> _jurusanOptions = [
    'SIJA (Sistem Informasi Jaringan dan Aplikasi)',
    'RPL (Rekayasa Perangkat Lunak)',
    'TKJ (Teknik Komputer dan Jaringan)',
    'DKV (Desain Komunikasi Visual)',
    'TJA (Teknik Jaringan Akses Telekomunikasi)',
  ];

  String _selectedStatusKarier = _statusKarierOptions.first;
  String _selectedJurusan = _jurusanOptions.first;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _angkatanController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _incrementAngkatan() {
    final current = int.tryParse(_angkatanController.text.trim()) ?? 1;
    setState(() {
      _angkatanController.text = (current + 1).toString();
    });
  }

  void _decrementAngkatan() {
    final current = int.tryParse(_angkatanController.text.trim()) ?? 1;
    if (current > 1) {
      setState(() {
        _angkatanController.text = (current - 1).toString();
      });
    }
  }

  String _mapStatusKarierToBackend(String label) {
    switch (label.toLowerCase()) {
      case 'bekerja':
        return 'bekerja';
      case 'wirausaha':
        return 'wirausaha';
      case 'kuliah':
        return 'pendidikan';
      case 'mencari kerja':
      default:
        return 'lainnya';
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<AuthProvider>().completeProfile({
        'status_karier': _mapStatusKarierToBackend(_selectedStatusKarier),
        'jurusan': _selectedJurusan,
        'angkatan': int.tryParse(_angkatanController.text.trim()) ?? 1,
        'no_hp': _phoneController.text.trim(),
        'bio': _bioController.text.trim(),
      });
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

  Future<void> _skip() async {
    // Hanya boleh dilewati kalau sudah benar-benar login (akun ada di server).
    final auth = context.read<AuthProvider>();
    if (auth.token == null) {
      setState(() => _error = 'Sesi login tidak ditemukan. Silakan masuk lagi.');
      return;
    }
    await auth.markProfileSetupSkipped();
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Tombol Kembali Panah Biru Tua (#0A2090) di Pojok Kiri Atas
              Padding(
                padding: const EdgeInsets.only(left: 18, top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF0A2090),
                      size: 24,
                    ),
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
              ),

              // 2. Konten Form Scrollable
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 6, 28, 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Judul Besar "Profil Alumni"
                        Text(
                          'Profil Alumni',
                          style: AppFonts.inter(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0A2090),
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Subjudul
                        Text(
                          'Lengkapi data pribadi berikut untuk melanjutkan',
                          style: AppFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF4B5563),
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Field 1: Status Karier (Dropdown)
                        _ProfileDropdownField(
                          label: 'Status Karier',
                          value: _selectedStatusKarier,
                          options: _statusKarierOptions,
                          enabled: !_loading,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedStatusKarier = val);
                            }
                          },
                        ),

                        const SizedBox(height: 16),

                        // Field 2: Jurusan (Dropdown)
                        _ProfileDropdownField(
                          label: 'Jurusan',
                          value: _selectedJurusan,
                          options: _jurusanOptions,
                          enabled: !_loading,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedJurusan = val);
                            }
                          },
                        ),

                        const SizedBox(height: 16),

                        // Field 3: Angkatan Ke (Input angka dengan stepper dua panah kecil atas-bawah di kanan)
                        Text(
                          'Angkatan Ke',
                          style: AppFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF555B66),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _angkatanController,
                          enabled: !_loading,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.next,
                          style: AppFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF555B66),
                          ),
                          decoration: InputDecoration(
                            hintText: '1',
                            hintStyle: AppFonts.inter(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF555B66),
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13.5,
                            ),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: _loading ? null : _incrementAngkatan,
                                    borderRadius: BorderRadius.circular(4),
                                    child: const Icon(
                                      Icons.arrow_drop_up,
                                      size: 20,
                                      color: Color(0xFFB8BDC5),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: _loading ? null : _decrementAngkatan,
                                    borderRadius: BorderRadius.circular(4),
                                    child: const Icon(
                                      Icons.arrow_drop_down,
                                      size: 20,
                                      color: Color(0xFFB8BDC5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFC4C4C4),
                                width: 1,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFC4C4C4),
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
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Field 4: Nomor Telepon
                        _ProfileTextField(
                          label: 'Nomor Telepon',
                          controller: _phoneController,
                          hint: 'admin123',
                          enabled: !_loading,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                        ),

                        const SizedBox(height: 16),

                        // Field 5: Bio (Textarea multi-baris)
                        _ProfileTextField(
                          label: 'Bio',
                          controller: _bioController,
                          hint: 'admin123',
                          enabled: !_loading,
                          maxLines: 4,
                          minLines: 4,
                          textInputAction: TextInputAction.newline,
                        ),

                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: AppFonts.inter(
                              fontSize: 12,
                              color: AppColors.error,
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Tombol Utama "Lanjutkan" (Biru Tua #0A2090, teks putih bold, bentuk pill)
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0A2090),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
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
                                    'Lanjutkan',
                                    style: AppFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Tombol Sekunder "Lewati" (Latar putih, border abu-abu sangat muda, teks biru tua bold)
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: _loading ? null : _skip,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(
                                color: Color(0xFFE2E4E8),
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              'Lewati',
                              style: AppFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0A2090),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Teks di Bawah Rata Tengah: "Sudah Memiliki Akun? Masuk Sekarang"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Masuk Sekarang',
                                style: AppFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0A2090),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: MediaQuery.paddingOf(context).bottom + 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDropdownField extends StatelessWidget {
  const _ProfileDropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final bool enabled;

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
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.arrow_drop_down,
            color: Color(0xFFB8BDC5),
            size: 26,
          ),
          style: AppFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF555B66),
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFC4C4C4),
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFC4C4C4),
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
          ),
          items: options
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF555B66),
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}

class _ProfileTextField extends StatelessWidget {
  const _ProfileTextField({
    required this.label,
    required this.controller,
    required this.hint,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.minLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool enabled;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int maxLines;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    final isMultiline = maxLines > 1;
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
          keyboardType: isMultiline ? TextInputType.multiline : keyboardType,
          textInputAction: textInputAction,
          maxLines: maxLines,
          minLines: minLines,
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
              color: const Color(0xFF555B66),
            ),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isMultiline ? 22 : 13.5,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFC4C4C4),
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFC4C4C4),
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
          ),
        ),
      ],
    );
  }
}


