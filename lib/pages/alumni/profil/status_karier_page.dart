import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';

/// Halaman Status Karier Alumni
/// Mengimplementasikan formulir pembaruan status karier sesuai desain:
/// 1. Bekerja (Nama Perusahaan, Posisi/Jabatan, Bidang Industri, Lokasi, Jenis Pekerjaan, Tanggal Mulai)
/// 2. Melanjutkan Pendidikan (Nama Perguruan Tinggi, Program Studi, Jenjang, Tahun Masuk, Status, Tanggal Mulai)
/// 3. Wirausaha (Nama Usaha, Bidang Usaha, Deskripsi Usaha, Tahun Mulai, Status Usaha)
class StatusKarierPage extends StatefulWidget {
  final String initialStatus;

  const StatusKarierPage({
    super.key,
    this.initialStatus = 'Bekerja',
  });

  @override
  State<StatusKarierPage> createState() => _StatusKarierPageState();
}

class _StatusKarierPageState extends State<StatusKarierPage> {
  late String _selectedStatus;

  // Controllers untuk "Bekerja"
  final _namaPerusahaanController =
      TextEditingController(text: 'PT Lorem Ipsum');
  final _posisiJabatanController =
      TextEditingController(text: 'Digital Marketing Internship');
  final _bidangIndustriController =
      TextEditingController(text: 'Teknologi & Informasi Software');
  final _lokasiKerjaController =
      TextEditingController(text: 'Jagakarsa, Jakarta Selatan');
  String _jenisPekerjaan = 'Paruh Waktu';
  final _tanggalMulaiBekerjaController =
      TextEditingController(text: '06 Juli 2026');

  // Controllers untuk "Melanjutkan Pendidikan"
  final _namaPerguruanTinggiController =
      TextEditingController(text: 'PT Lorem Ipsum');
  final _programStudiController =
      TextEditingController(text: 'Digital Marketing Internship');
  final _jenjangPendidikanController =
      TextEditingController(text: 'Teknologi & Informasi Software');
  final _tahunMasukController =
      TextEditingController(text: 'Jagakarsa, Jakarta Selatan');
  String _statusPendidikan = 'Paruh Waktu';
  final _tanggalMulaiPendidikanController =
      TextEditingController(text: '06 Juli 2026');

  // Controllers untuk "Wirausaha"
  final _namaUsahaController = TextEditingController(text: 'PT Lorem Ipsum');
  final _bidangUsahaController =
      TextEditingController(text: 'Digital Marketing Internship');
  final _deskripsiUsahaController =
      TextEditingController(text: 'Teknologi & Informasi Software');
  final _tahunMulaiUsahaController =
      TextEditingController(text: 'Jagakarsa, Jakarta Selatan');
  String _statusUsaha = 'Paruh Waktu';

  // Controllers untuk "Aktivitas Lainnya" (Gambar 1)
  final _aktivitasSaatIniController =
      TextEditingController(text: 'PT Lorem Ipsum');
  final _minatBidangPekerjaanController =
      TextEditingController(text: 'Digital Marketing Internship');
  final _kesediaanMenerimaLowonganController =
      TextEditingController(text: 'Teknologi & Informasi Software');

  static const List<String> _statusOptions = [
    'Bekerja',
    'Melanjutkan Pendidikan',
    'Wirausaha',
    'Aktivitas Lainnya',
  ];

  static const List<String> _paruhWaktuOptions = [
    'Paruh Waktu',
    'Purna Waktu',
    'Magang / PKL',
    'Freelance',
    'Kontrak',
  ];

  static const List<String> _pendidikanStatusOptions = [
    'Paruh Waktu',
    'Penuh Waktu',
    'Aktif',
    'Lulus',
  ];

  static const List<String> _usahaStatusOptions = [
    'Paruh Waktu',
    'Penuh Waktu',
    'Aktif',
    'Rintisan (Startup)',
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
  }

  @override
  void dispose() {
    _namaPerusahaanController.dispose();
    _posisiJabatanController.dispose();
    _bidangIndustriController.dispose();
    _lokasiKerjaController.dispose();
    _tanggalMulaiBekerjaController.dispose();

    _namaPerguruanTinggiController.dispose();
    _programStudiController.dispose();
    _jenjangPendidikanController.dispose();
    _tahunMasukController.dispose();
    _tanggalMulaiPendidikanController.dispose();

    _namaUsahaController.dispose();
    _bidangUsahaController.dispose();
    _deskripsiUsahaController.dispose();
    _tahunMulaiUsahaController.dispose();

    _aktivitasSaatIniController.dispose();
    _minatBidangPekerjaanController.dispose();
    _kesediaanMenerimaLowonganController.dispose();
    super.dispose();
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Melanjutkan Pendidikan':
        return Icons.school_rounded;
      case 'Wirausaha':
        return Icons.storefront_rounded;
      case 'Aktivitas Lainnya':
        return Icons.search_rounded;
      case 'Bekerja':
      default:
        return Icons.business_center_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // 1. Header (Tombol Kembali & Judul "Status Karier")
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFE5E7EB),
                            width: 1.2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.chevron_left_rounded,
                          color: Color(0xFF0B1F9E),
                          size: 26,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Status Karier',
                        textAlign: TextAlign.center,
                        style: AppFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0B1F9E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 38), // Penyeimbang tombol kembali
                  ],
                ),
              ),

              // 2. Formulir Input Status Karier
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section Header: "Status Karier Saat ini"
                      Text(
                        'Status Karier Saat ini',
                        style: AppFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF111111),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Dropdown Status Karier Saat ini (Card dengan Ikon)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFD1D5DB),
                            width: 1.2,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedStatus,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Color(0xFF0B1F9E),
                              size: 26,
                            ),
                            items: _statusOptions.map((status) {
                              return DropdownMenuItem<String>(
                                value: status,
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEBF1FD),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        _getStatusIcon(status),
                                        color: const Color(0xFF0B1F9E),
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      status,
                                      style: AppFonts.inter(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0B1F9E),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (newVal) {
                              if (newVal != null) {
                                setState(() => _selectedStatus = newVal);
                              }
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Form dinamis berdasarkan pilihan status karier
                      if (_selectedStatus == 'Bekerja') ...[
                        _buildFormBekerja(),
                      ] else if (_selectedStatus ==
                          'Melanjutkan Pendidikan') ...[
                        _buildFormPendidikan(),
                      ] else if (_selectedStatus == 'Wirausaha') ...[
                        _buildFormWirausaha(),
                      ] else ...[
                        _buildFormAktivitasLainnya(),
                      ],

                      const SizedBox(height: 28),

                      // Tombol Simpan Perubahan (Full width navy pill)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Status karier berhasil disimpan ($_selectedStatus)',
                                  style: AppFonts.inter(),
                                ),
                                backgroundColor: const Color(0xFF0B1F9E),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0B1F9E),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Text(
                            'Simpan Perubahan',
                            style: AppFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. Form Dinamis untuk Status "Bekerja"
  Widget _buildFormBekerja() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          label: 'Nama Perusahaan',
          controller: _namaPerusahaanController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Posisi Atau Jabatan',
          controller: _posisiJabatanController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Bidang Industri',
          controller: _bidangIndustriController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Lokasi Kerja',
          controller: _lokasiKerjaController,
        ),
        const SizedBox(height: 16),
        _buildDropdownField(
          label: 'Jenis Pekerjaan',
          value: _jenisPekerjaan,
          options: _paruhWaktuOptions,
          onChanged: (val) {
            if (val != null) setState(() => _jenisPekerjaan = val);
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Tanggal Mulai bekerja',
          controller: _tanggalMulaiBekerjaController,
          suffixIcon: Icons.calendar_today_outlined,
        ),
      ],
    );
  }

  /// 2. Form Dinamis untuk Status "Melanjutkan Pendidikan"
  Widget _buildFormPendidikan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          label: 'Nama Perguruan Tinggi',
          controller: _namaPerguruanTinggiController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Program Studi',
          controller: _programStudiController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Jenjang Pendidikan',
          controller: _jenjangPendidikanController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Tahun Masuk',
          controller: _tahunMasukController,
        ),
        const SizedBox(height: 16),
        _buildDropdownField(
          label: 'Status Pendidikan',
          value: _statusPendidikan,
          options: _pendidikanStatusOptions,
          onChanged: (val) {
            if (val != null) setState(() => _statusPendidikan = val);
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Tanggal Mulai Pendidikan',
          controller: _tanggalMulaiPendidikanController,
          suffixIcon: Icons.calendar_today_outlined,
        ),
      ],
    );
  }

  /// 3. Form Dinamis untuk Status "Wirausaha"
  Widget _buildFormWirausaha() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          label: 'Nama Usaha',
          controller: _namaUsahaController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Bidang Usaha',
          controller: _bidangUsahaController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Deskripsi Usaha',
          controller: _deskripsiUsahaController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Tahun Mulai Usaha',
          controller: _tahunMulaiUsahaController,
        ),
        const SizedBox(height: 16),
        _buildDropdownField(
          label: 'Status Usaha',
          value: _statusUsaha,
          options: _usahaStatusOptions,
          onChanged: (val) {
            if (val != null) setState(() => _statusUsaha = val);
          },
        ),
      ],
    );
  }

  /// 4. Form Dinamis untuk Status "Aktivitas Lainnya" (Gambar 1)
  Widget _buildFormAktivitasLainnya() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          label: 'Aktivitas Saat Ini',
          controller: _aktivitasSaatIniController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Minat Bidang Pekerjaan',
          controller: _minatBidangPekerjaanController,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Kesediaan Menerima Informasi Lowongan',
          controller: _kesediaanMenerimaLowonganController,
        ),
      ],
    );
  }

  /// Helper untuk Input Text Form
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    IconData? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF111111),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFD1D5DB),
              width: 1.0,
            ),
          ),
          child: TextField(
            controller: controller,
            style: AppFonts.inter(
              fontSize: 13.5,
              color: const Color(0xFF1F2937),
            ),
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: InputBorder.none,
              isDense: true,
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, size: 18, color: const Color(0xFF9CA3AF))
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  /// Helper untuk Input Dropdown Form
  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF111111),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFD1D5DB),
              width: 1.0,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: options.contains(value) ? value : options.first,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF6B7280),
                size: 22,
              ),
              items: options.map((opt) {
                return DropdownMenuItem<String>(
                  value: opt,
                  child: Text(
                    opt,
                    style: AppFonts.inter(
                      fontSize: 13.5,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

