import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../providers/auth_provider.dart';

/// Halaman "Profil Saya" (Edit Profil Siswa / Pengguna)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class EditProfilPage extends StatefulWidget {
  final VoidCallback? onBack;

  const EditProfilPage({
    super.key,
    this.onBack,
  });

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  late final TextEditingController _namaController;
  late final TextEditingController _sekolahController;
  late final TextEditingController _jurusanController;
  late final TextEditingController _kelasController;
  late final TextEditingController _nisController;
  late final TextEditingController _deskripsiController;
  late final TextEditingController _noTelpController;
  late final TextEditingController _emailController;
  late final TextEditingController _alamatController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider?>();
    final user = auth?.user;

    _namaController = TextEditingController(
      text: (user?.name != null && user!.name.trim().isNotEmpty)
          ? user.name.trim()
          : 'El Razqa Chaeruzzaman',
    );
    _sekolahController = TextEditingController(
      text: (user?.sekolah != null && user!.sekolah!.trim().isNotEmpty)
          ? user.sekolah!.trim()
          : 'SMK Negeri 1 Cibinong',
    );
    _jurusanController = TextEditingController(
      text: (user?.jurusan != null && user!.jurusan!.trim().isNotEmpty)
          ? user.jurusan!.trim()
          : 'Sistem Informasi Jaringan dan Aplikasi',
    );
    _kelasController = TextEditingController(
      text: (user?.kelas != null && user!.kelas!.trim().isNotEmpty)
          ? user.kelas!.trim()
          : 'Kelas XIII',
    );
    _nisController = TextEditingController(
      text: (user?.nis != null && user!.nis!.trim().isNotEmpty)
          ? user.nis!.trim()
          : '2023101234',
    );
    _deskripsiController = TextEditingController(
      text: (user?.bio != null && user!.bio!.trim().isNotEmpty)
          ? user.bio!.trim()
          : 'Siswa aktif jurusan SIJA yang berfokus pada pengembangan aplikasi dan jaringan.',
    );
    _noTelpController = TextEditingController(
      text: (user?.noHp != null && user!.noHp!.trim().isNotEmpty)
          ? user.noHp!.trim()
          : '081234567890',
    );
    _emailController = TextEditingController(
      text: (user?.email != null && user!.email.trim().isNotEmpty)
          ? user.email.trim()
          : 'elrazqa@gmail.com',
    );
    _alamatController = TextEditingController(
      text: (user?.alamat != null && user!.alamat!.trim().isNotEmpty)
          ? user.alamat!.trim()
          : 'Jl. Raya Cibinong No. 12, Bogor, Jawa Barat',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _sekolahController.dispose();
    _jurusanController.dispose();
    _kelasController.dispose();
    _nisController.dispose();
    _deskripsiController.dispose();
    _noTelpController.dispose();
    _emailController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final nama = _namaController.text.trim();
    if (nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nama lengkap tidak boleh kosong', style: AppFonts.inter()),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider?>();
    if (auth != null) {
      final payload = {
        'name': nama,
        'sekolah': _sekolahController.text.trim(),
        'jurusan': _jurusanController.text.trim(),
        'kelas': _kelasController.text.trim(),
        'nis': _nisController.text.trim(),
        'bio': _deskripsiController.text.trim(),
        'no_hp': _noTelpController.text.trim(),
        'email': _emailController.text.trim(),
        'alamat': _alamatController.text.trim(),
      };
      try {
        await auth.completeProfile(payload);
      } catch (_) {
        // Jika offline, tetap perbarui cache lokal agar perubahan tampil
      }
      await auth.updateUserProfileLocally(payload);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Profil berhasil diperbarui!',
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

  void _showCameraPickerNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Membuka pemilih foto profil...',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0A2090),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider?>();
    final user = auth?.user;

    final displayName = _namaController.text.trim().isNotEmpty
        ? _namaController.text.trim()
        : (user?.name ?? 'El Razqa Chaeruzzaman');

    final initials = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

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
                // 1. Soft Gradient Background di bagian atas
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 220,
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

                // 2. Konten Halaman Form
                SafeArea(
                  child: Column(
                    children: [
                      // Header App Bar (Tombol Kembali di Kiri, Judul "Profil Saya" di Tengah)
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
                              'Profil Saya',
                              style: AppFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0A2090),
                              ),
                            ),

                            // Spacer penyeimbang
                            const SizedBox(width: 40),
                          ],
                        ),
                      ),

                      // Form Body Scrollable
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),

                              // Avatar ER dengan Badge Kamera di Pojok Bawah Kanan
                              Center(
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 96,
                                      height: 96,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF0A2090).withOpacity(0.08),
                                            blurRadius: 16,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        initials.isNotEmpty ? initials : 'ER',
                                        style: AppFonts.inter(
                                          fontSize: 34,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF0A2090),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: InkWell(
                                        onTap: _showCameraPickerNotice,
                                        borderRadius: BorderRadius.circular(16),
                                        child: Container(
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF0A2090),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 2.5),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.12),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.camera_alt_rounded,
                                            color: Colors.white,
                                            size: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 28),

                              // ================= SECTION 1: Informasi Pribadi =================
                              Text(
                                'Informasi Pribadi',
                                style: AppFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF0A2090),
                                ),
                              ),
                              const SizedBox(height: 14),

                              _buildFormField(
                                label: 'Nama Lengkap',
                                controller: _namaController,
                                placeholder: 'Yeyen Nurhilah',
                              ),
                              const SizedBox(height: 14),

                              _buildFormField(
                                label: 'Asal Sekolah',
                                controller: _sekolahController,
                                placeholder: 'SMKN 29 Depok',
                              ),
                              const SizedBox(height: 14),

                              _buildFormField(
                                label: 'Jurusan',
                                controller: _jurusanController,
                                placeholder: 'Kecantikan',
                              ),
                              const SizedBox(height: 14),

                              if (user?.role.toLowerCase() != 'alumni') ...[
                                _buildFormField(
                                  label: 'Kelas',
                                  controller: _kelasController,
                                  placeholder: 'Kelas XIII',
                                ),
                                const SizedBox(height: 14),
                              ],

                              _buildFormField(
                                label: user?.role.toLowerCase() == 'alumni'
                                    ? 'Nomor Induk Keluarga (NIK)'
                                    : 'Nomor Induk Siswa (NIS)',
                                controller: _nisController,
                                placeholder: '10230103193938',
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 14),

                              _buildFormField(
                                label: 'Deskripsi',
                                controller: _deskripsiController,
                                placeholder: '.....',
                                maxLines: 4,
                                minLines: 3,
                              ),

                              const SizedBox(height: 26),

                              // ================= SECTION 2: Kontak =================
                              Text(
                                'Kontak',
                                style: AppFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF0A2090),
                                ),
                              ),
                              const SizedBox(height: 14),

                              _buildFormField(
                                label: 'No. Telp',
                                controller: _noTelpController,
                                placeholder: '0892174823',
                                keyboardType: TextInputType.phone,
                              ),
                              const SizedBox(height: 14),

                              _buildFormField(
                                label: 'E-Mail',
                                controller: _emailController,
                                placeholder: 'yeyen123@gmail.com',
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 14),

                              _buildFormField(
                                label: 'Alamat',
                                controller: _alamatController,
                                placeholder: 'Depok Baru',
                                maxLines: 3,
                                minLines: 2,
                              ),

                              const SizedBox(height: 28),

                              // ================= Tombol "Simpan Perubahan" =================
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
                                          'Simpan Perubahan',
                                          style: AppFonts.inter(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 36),
                            ],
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

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    int maxLines = 1,
    int minLines = 1,
    TextInputType keyboardType = TextInputType.text,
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
          maxLines: maxLines,
          minLines: minLines,
          keyboardType: keyboardType,
          style: AppFonts.inter(
            fontSize: 13.5,
            color: const Color(0xFF111827),
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: AppFonts.inter(
              fontSize: 13.5,
              color: const Color(0xFF9CA3AF),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: Colors.white,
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

/// Alias sesuai nama di desain "Profil Saya"
typedef ProfilSayaPage = EditProfilPage;

