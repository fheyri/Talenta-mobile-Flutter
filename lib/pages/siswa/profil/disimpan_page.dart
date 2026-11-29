import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/lowongan_model.dart';
import '../../../providers/auth_provider.dart';
import '../peluang/detail_lowongan_page.dart';

/// Model Lowongan yang Disimpan
class SavedJobItem {
  final String id;
  final String title;
  final String company;
  final String city;
  final String province;
  final String employmentType;
  final String deadline;
  bool isBookmarked;
  final LowonganModel? rawJob;

  SavedJobItem({
    required this.id,
    required this.title,
    required this.company,
    required this.city,
    required this.province,
    required this.employmentType,
    required this.deadline,
    this.isBookmarked = true,
    this.rawJob,
  });

  String get location => province.isNotEmpty ? '$city, $province' : city;
}

/// Halaman "Disimpan" (Lamaran / Lowongan Disimpan pada Profil Siswa)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class DisimpanPage extends StatefulWidget {
  final VoidCallback? onBack;

  const DisimpanPage({
    super.key,
    this.onBack,
  });

  @override
  State<DisimpanPage> createState() => _DisimpanPageState();
}

class _DisimpanPageState extends State<DisimpanPage> {
  // Fallback guest mode
  List<SavedJobItem> _savedJobs = [
    SavedJobItem(
      id: 'saved_1',
      title: 'Front-End Developer (Magang)',
      company: 'PT Solu Filantropi',
      city: 'Jakarta Selatan',
      province: 'DKI Jakarta',
      employmentType: 'Full Time ( On Site )',
      deadline: '17 Oktober 2026',
      isBookmarked: true,
    ),
  ];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadBookmarks());
  }

  Future<void> _loadBookmarks() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    if (token == null || token.isEmpty) return;

    setState(() => _isLoading = true);
    final jobs = await auth!.service.fetchBookmarks(token);
    if (!mounted) return;
    if (jobs != null) {
      setState(() {
        _savedJobs = jobs.map((j) {
          final parts = j.lokasi
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
          return SavedJobItem(
            id: '${j.id}',
            title: j.judul,
            company: j.namaPerusahaan,
            city: parts.isNotEmpty ? parts.first : 'Indonesia',
            province: parts.length > 1 ? parts.sublist(1).join(', ') : '',
            employmentType: j.tipe,
            deadline: j.batasWaktu,
            isBookmarked: true,
            rawJob: j,
          );
        }).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleBookmark(SavedJobItem item) async {
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    final numericId = int.tryParse(item.id);
    if (token != null && token.isNotEmpty && numericId != null && numericId > 0) {
      await auth!.service.toggleJobBookmark(token: token, jobId: numericId);
    }

    if (!mounted) return;
    setState(() {
      item.isBookmarked = !item.isBookmarked;
      if (!item.isBookmarked) {
        _savedJobs.removeWhere((j) => j.id == item.id);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          item.isBookmarked
              ? 'Lowongan berhasil disimpan'
              : 'Lowongan dihapus dari daftar simpan',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0A2090),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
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
                              'Disimpan',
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

                              // Judul Section "Lamaran Disimpan"
                              Text(
                                'Lamaran Disimpan',
                                style: AppFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Lihat Lamaran yang disimpan',
                                style: AppFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Daftar Kartu Lowongan Disimpan
                              if (_isLoading)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 48),
                                  child: Center(child: CircularProgressIndicator()),
                                )
                              else if (_savedJobs.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 48),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.bookmark_border_rounded,
                                          size: 48,
                                          color: Colors.grey.shade300,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Belum ada lowongan yang disimpan.',
                                          style: AppFonts.inter(
                                            fontSize: 14,
                                            color: const Color(0xFF9CA3AF),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: _savedJobs
                                      .map((item) => Padding(
                                            padding: const EdgeInsets.only(bottom: 16),
                                            child: _buildSavedJobCard(item),
                                          ))
                                      .toList(),
                                ),

                              const SizedBox(height: 40),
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

  /// Kartu Lowongan Disimpan Sesuai Screenshot
  Widget _buildSavedJobCard(SavedJobItem item) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DetailLowonganPage(lowongan: item.rawJob),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Area Atas: Logo, Info Posisi, dan Bookmark Solid
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo PT Solu Filantropi
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
                    ),
                    alignment: Alignment.center,
                    child: RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: 'us',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          TextSpan(
                            text: 'n',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Informasi Posisi & Perusahaan
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: AppFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.company,
                          style: AppFonts.inter(
                            fontSize: 13,
                            color: const Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Lokasi
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Color(0xFF3B82F6),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.location,
                                style: AppFonts.inter(
                                  fontSize: 12.5,
                                  color: const Color(0xFF6B7280),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Chip Tipe Kerja: Full Time ( On Site )
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.employmentType,
                            style: AppFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bookmark Solid Icon Kanan Atas
                  InkWell(
                    onTap: () => _toggleBookmark(item),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        item.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: const Color(0xFF2563EB),
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Garis Pemisah Tipis
            const Divider(height: 1, color: Color(0xFFE5E7EB), thickness: 1),

            // Area Bawah: Batas Tanggal & Tautan Biru "Detail Posisi"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Batas Tanggal
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Batas : ${item.deadline}',
                            style: AppFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF4B5563),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Tautan Biru "Detail Posisi"
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DetailLowonganPage(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Text(
                        'Detail Posisi',
                        style: AppFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2563EB),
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
}

/// Alias sesuai penamaan di profil "Disimpan"
typedef LowonganDisimpanPage = DisimpanPage;

