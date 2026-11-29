import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/lowongan_model.dart';
import '../../../providers/auth_provider.dart';
import '../peluang/detail_lowongan_page.dart';

/// Model Item Riwayat Lamaran
class RiwayatLamaranItem {
  final String id;
  final String title;
  final String company;
  final String city;
  final String province;
  final String employmentType;
  final String deadline;
  final String status;
  final String appliedDate;
  bool isBookmarked;
  final LowonganModel? rawJob;

  RiwayatLamaranItem({
    required this.id,
    required this.title,
    required this.company,
    required this.city,
    required this.province,
    required this.employmentType,
    required this.deadline,
    this.status = 'Terkirim',
    this.appliedDate = '10 Oktober 2026',
    this.isBookmarked = true,
    this.rawJob,
  });

  String get location => province.isNotEmpty ? '$city, $province' : city;
}

/// Halaman "Riwayat Lamaran" (Menu Riwayat pada Profil Siswa)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class RiwayatLamaranPage extends StatefulWidget {
  final VoidCallback? onBack;

  const RiwayatLamaranPage({
    super.key,
    this.onBack,
  });

  @override
  State<RiwayatLamaranPage> createState() => _RiwayatLamaranPageState();
}

class _RiwayatLamaranPageState extends State<RiwayatLamaranPage> {
  List<RiwayatLamaranItem> _appliedJobs = [
    RiwayatLamaranItem(
      id: 'job_1',
      title: 'Front-End Developer (Magang)',
      company: 'PT Solu Filantropi',
      city: 'Jakarta Selatan',
      province: 'DKI Jakarta',
      employmentType: 'Full Time ( On Site )',
      deadline: '17 Oktober 2026',
      status: 'Sedang Ditinjau',
      appliedDate: '12 Oktober 2026',
      isBookmarked: true,
    ),
  ];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadJobHistory());
  }

  String _formatDateLabel(dynamic raw) {
    final txt = raw?.toString().trim() ?? '';
    if (txt.isEmpty) return 'Baru saja';
    final parsed = DateTime.tryParse(txt);
    if (parsed == null) return txt;
    final l = parsed.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${l.day} ${months[l.month - 1]} ${l.year}';
  }

  Future<void> _loadJobHistory() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    if (token == null || token.isEmpty) return;

    setState(() => _isLoading = true);
    final rows = await auth!.service.fetchJobHistory(token);
    if (!mounted) return;
    if (rows != null) {
      setState(() {
        _appliedJobs = rows.map((row) {
          final j = LowonganModel.fromJson(row);
          final parts = j.lokasi
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
          final aksi = (row['aksi'] ?? '').toString();
          return RiwayatLamaranItem(
            id: '${j.id}',
            title: j.judul,
            company: j.namaPerusahaan,
            city: parts.isNotEmpty ? parts.first : 'Indonesia',
            province: parts.length > 1 ? parts.sublist(1).join(', ') : '',
            employmentType: j.tipe,
            deadline: j.batasWaktu,
            status: aksi == 'lamar' ? 'Lamaran Terkirim' : 'Lowongan Dilihat',
            appliedDate: _formatDateLabel(row['viewed_at'] ?? row['waktu_posting']),
            isBookmarked: j.isBookmarked,
            rawJob: j,
          );
        }).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _showApplicationStatusSheet(RiwayatLamaranItem item) {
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
            Text(
              'Status Lamaran',
              style: AppFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.status,
                          style: AppFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF15803D),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Diajukan pada ${item.appliedDate}',
                          style: AppFonts.inter(
                            fontSize: 12.5,
                            color: const Color(0xFF166534),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Lamaran kamu telah diterima oleh tim HR ${item.company} dan saat ini sedang dalam proses evaluasi berkas portofolio & kompetensi.',
              style: AppFonts.inter(
                fontSize: 13,
                color: const Color(0xFF4B5563),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                    ),
                    child: Text(
                      'Tutup',
                      style: AppFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF4B5563)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DetailLowonganPage(lowongan: item.rawJob),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A2090),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      'Detail Lowongan',
                      style: AppFonts.inter(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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
                              'Riwayat',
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

                              // Judul Section "Riwayat Lamaran"
                              Text(
                                'Riwayat Lamaran',
                                style: AppFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Riwayat Lowongan yang di lamar',
                                style: AppFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Daftar Kartu Riwayat Lamaran
                              if (_isLoading)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40),
                                  child: Center(child: CircularProgressIndicator()),
                                )
                              else if (_appliedJobs.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 40),
                                  child: Center(
                                    child: Text(
                                      'Belum ada lowongan yang dilamar.',
                                      style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF9CA3AF)),
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: _appliedJobs
                                      .map((item) => Padding(
                                            padding: const EdgeInsets.only(bottom: 16),
                                            child: _buildApplicationCard(item),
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

  /// Kartu Lowongan yang Dilamar Sesuai Desain
  Widget _buildApplicationCard(RiwayatLamaranItem item) {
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
            // Area Atas: Logo, Info Posisi, dan Bookmark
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

                  // Bookmark Icon Kanan Atas
                  InkWell(
                    onTap: () {
                      setState(() => item.isBookmarked = !item.isBookmarked);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        item.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: const Color(0xFF2563EB),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Garis Pemisah Tipis
            const Divider(height: 1, color: Color(0xFFE5E7EB), thickness: 1),

            // Area Bawah: Batas Tanggal & Tombol "Lihat Lamaran"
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

                  // Tombol Pill Navy "Lihat Lamaran"
                  ElevatedButton(
                    onPressed: () => _showApplicationStatusSheet(item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A2090),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      'Lihat Lamaran',
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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

/// Alias sesuai nama rute di profil "Riwayat"
typedef RiwayatPage = RiwayatLamaranPage;

