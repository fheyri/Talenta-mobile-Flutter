import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';

/// Model Sertifikasi
class SertifikasiItem {
  final String id;
  String title;
  String issuer;
  String year;
  String? logoUrl;
  String? credentialUrl;

  SertifikasiItem({
    required this.id,
    required this.title,
    required this.issuer,
    required this.year,
    this.logoUrl,
    this.credentialUrl,
  });
}

/// Halaman "Keahlian & Sertifikasi"
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class KeahlianSertifikasiPage extends StatefulWidget {
  final VoidCallback? onBack;

  const KeahlianSertifikasiPage({
    super.key,
    this.onBack,
  });

  @override
  State<KeahlianSertifikasiPage> createState() => _KeahlianSertifikasiPageState();
}

class _KeahlianSertifikasiPageState extends State<KeahlianSertifikasiPage> {
  // Daftar Keahlian / Kompetensi Default sesuai Screenshot
  final List<String> _skills = [
    'UI/UX Design',
    'Front-End Developer',
    'HTML',
    'CSS',
  ];

  // Daftar Sertifikasi Default sesuai Screenshot
  final List<SertifikasiItem> _certificates = [
    SertifikasiItem(
      id: 'cert_1',
      title: 'Digital Marketing Telkom DigiUp 2025',
      issuer: 'PT Telkomsel Indonesia',
      year: '2025',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/bc/Telkom_Indonesia_2013.svg/320px-Telkom_Indonesia_2013.svg.png',
    ),
    SertifikasiItem(
      id: 'cert_2',
      title: 'Digital Marketing Telkom DigiUp 2025',
      issuer: 'PT Telkomsel Indonesia',
      year: '2025',
      logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/bc/Telkom_Indonesia_2013.svg/320px-Telkom_Indonesia_2013.svg.png',
    ),
  ];

  bool _isSaving = false;

  void _showAddSkillDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Judul di Kiri & Tombol 'X' di Kanan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Tambah Keahlian & Kompetensi',
                      style: AppFonts.inter(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: BorderRadius.circular(12),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Text(
                        'X',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Input Pill dengan Placeholder "......"
              TextField(
                controller: controller,
                autofocus: false,
                style: AppFonts.inter(fontSize: 14, color: const Color(0xFF111827)),
                decoration: InputDecoration(
                  hintText: '......',
                  hintStyle: AppFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF9CA3AF),
                    letterSpacing: 1.5,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Color(0xFF0A2090), width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Tombol Tambah Pill Navy di Kanan Bawah
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: () {
                      final newSkill = controller.text.trim();
                      if (newSkill.isNotEmpty && !_skills.contains(newSkill)) {
                        setState(() => _skills.add(newSkill));
                      }
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A2090),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Tambah',
                      style: AppFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removeSkill(String skill) {
    setState(() => _skills.remove(skill));
  }

  void _showAddOrEditCertDialog({SertifikasiItem? item}) {
    final titleCtrl = TextEditingController(text: item?.title ?? 'Telkom DigiUp 2025');
    final issuerCtrl = TextEditingController(text: item?.issuer ?? 'Telkom Indonesia');
    final yearCtrl = TextEditingController(text: item?.year ?? '2025');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Judul di Kiri & Tombol 'X' di Kanan (Gambar 5)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      item == null ? 'Tambah Sertifikasi' : 'Ubah Sertifikasi',
                      style: AppFonts.inter(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(ctx),
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Text(
                          'X',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                _buildCertDialogField('Nama Kegiatan', titleCtrl, 'Telkom DigiUp 2025'),
                const SizedBox(height: 14),
                _buildCertDialogField('Nama Penyelenggara', issuerCtrl, 'Telkom Indonesia'),
                const SizedBox(height: 14),
                _buildCertDialogField('Tahun Kegiatan', yearCtrl, '2025', keyboardType: TextInputType.number),
                const SizedBox(height: 14),

                // Foto Sertifikat Upload Box
                Text(
                  'Foto Sertifikat',
                  style: AppFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
                ),
                const SizedBox(height: 6),
                _buildUploadBox('Unggah Dokumen'),
                const SizedBox(height: 14),

                // Logo Perusahaan Upload Box
                Text(
                  'Logo Perusahaan',
                  style: AppFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
                ),
                const SizedBox(height: 6),
                _buildUploadBox('Unggah Dokumen'),

                const SizedBox(height: 20),

                // Tombol Tambah di kanan bawah
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final issuer = issuerCtrl.text.trim();
                      final year = yearCtrl.text.trim();

                      if (title.isNotEmpty && issuer.isNotEmpty) {
                        setState(() {
                          if (item != null) {
                            item.title = title;
                            item.issuer = issuer;
                            item.year = year;
                          } else {
                            _certificates.add(
                              SertifikasiItem(
                                id: 'cert_${DateTime.now().millisecondsSinceEpoch}',
                                title: title,
                                issuer: issuer,
                                year: year.isNotEmpty ? year : '2026',
                              ),
                            );
                          }
                        });
                      }
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A2090),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(
                      item == null ? 'Tambah' : 'Simpan',
                      style: AppFonts.inter(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadBox(String placeholder) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD1D5DB), width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(Icons.file_upload_outlined, size: 20, color: Color(0xFF9CA3AF)),
          const SizedBox(width: 10),
          Text(
            placeholder,
            style: AppFonts.inter(fontSize: 12, color: const Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  Widget _buildCertDialogField(String label, TextEditingController controller, String placeholder, {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF111827)),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: AppFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB), width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF0A2090), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDialogField(String label, TextEditingController controller, String placeholder, {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: const Color(0xFF374151)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppFonts.inter(fontSize: 13.5),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: AppFonts.inter(fontSize: 12.5, color: const Color(0xFF9CA3AF)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF0A2090), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDeleteCert(SertifikasiItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Sertifikasi?',
          style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${item.title}" dari profil kamu?',
          style: AppFonts.inter(fontSize: 13, color: const Color(0xFF4B5563)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: AppFonts.inter(color: const Color(0xFF6B7280), fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _certificates.removeWhere((c) => c.id == item.id));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'Hapus',
              style: AppFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showCertificatePreview(SertifikasiItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildTelkomLogoBox(),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: AppFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.issuer} • ${item.year}',
                        style: AppFonts.inter(fontSize: 13, color: const Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: Color(0xFF0A2090), size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Sertifikasi ini terverifikasi dan tercatat dalam sistem kompetensi TALENTA.',
                      style: AppFonts.inter(fontSize: 12.5, color: const Color(0xFF374151), height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A2090),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('Tutup', style: AppFonts.inter(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Keahlian & Sertifikasi berhasil diperbarui!',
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
                // 1. Gradien halus biru di atas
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
                              'Keahlian & Sertifikasi',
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

                      // Konten Scrollable
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),

                              // ================= SECTION 1: Keahlian & Kompetensi =================
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Keahlian & Kompetensi',
                                          style: AppFonts.inter(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Keahlian yang kamu miliki',
                                          style: AppFonts.inter(
                                            fontSize: 13,
                                            color: const Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  _buildAddPillButton(
                                    key: const Key('btn_tambah_keahlian'),
                                    label: '+ Tambah',
                                    onTap: _showAddSkillDialog,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Daftar Pill Chips Keahlian
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: _skills.map((skill) => _buildSkillChip(skill)).toList(),
                              ),

                              const SizedBox(height: 36),

                              // ================= SECTION 2: Sertifikasi =================
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Sertifikasi',
                                          style: AppFonts.inter(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Sertifikasi yang kamu miliki',
                                          style: AppFonts.inter(
                                            fontSize: 13,
                                            color: const Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  _buildAddPillButton(
                                    label: '+ Tambah',
                                    onTap: () => _showAddOrEditCertDialog(),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Daftar Item Sertifikasi
                              if (_certificates.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  child: Center(
                                    child: Text(
                                      'Belum ada sertifikasi yang ditambahkan.',
                                      style: AppFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF)),
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: _certificates
                                      .map((cert) => Padding(
                                            padding: const EdgeInsets.only(bottom: 14),
                                            child: _buildCertificateRow(cert),
                                          ))
                                      .toList(),
                                ),

                              const SizedBox(height: 48),

                              // ================= Tombol Simpan Perubahan =================
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isSaving ? null : _handleSave,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0A2090),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  child: _isSaving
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

  /// Tombol Kecil Pill "+ Tambah" Navy
  Widget _buildAddPillButton({
    Key? key,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0A2090),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// Pill Chip Keahlian Navy dengan Ikon 'x' di Kanan
  Widget _buildSkillChip(String skill) {
    return Container(
      padding: const EdgeInsets.only(left: 14, right: 10, top: 7, bottom: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2090),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            skill,
            style: AppFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => _removeSkill(skill),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Text(
                '✕',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Baris Kartu Sertifikasi Sesuai Desain
  Widget _buildCertificateRow(SertifikasiItem cert) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo Telkom Indonesia
          _buildTelkomLogoBox(),

          const SizedBox(width: 12),

          // Judul dan Detail Penerbit
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cert.title,
                  style: AppFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${cert.issuer}  •  ${cert.year}',
                  style: AppFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // 3 Tombol Aksi Kanan (Lihat, Edit, Hapus)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Ikon Dokumen / Lihat
              _buildSmallActionButton(
                icon: Icons.description_outlined,
                color: const Color(0xFF6B7280),
                onTap: () => _showCertificatePreview(cert),
              ),
              const SizedBox(width: 6),

              // 2. Ikon Edit / Pensil
              _buildSmallActionButton(
                icon: Icons.edit_outlined,
                color: const Color(0xFF6B7280),
                onTap: () => _showAddOrEditCertDialog(item: cert),
              ),
              const SizedBox(width: 6),

              // 3. Ikon Hapus / Tempat Sampah
              _buildSmallActionButton(
                icon: Icons.delete_outline_rounded,
                color: const Color(0xFFEF4444),
                onTap: () => _confirmDeleteCert(cert),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Kotak Rounded Logo Telkom Indonesia
  Widget _buildTelkomLogoBox() {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFDC2626),
                ),
                child: const Center(
                  child: Text(
                    'T',
                    style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Text(
                'Telkom',
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const Text(
            'Indonesia',
            style: TextStyle(
              fontSize: 6,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Tombol Aksi Persegi Kecil (Outline)
  Widget _buildSmallActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 14,
          color: color,
        ),
      ),
    );
  }
}
