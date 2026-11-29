import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../providers/auth_provider.dart';
import 'detail_hasil_psikotes_page.dart';

/// Model Item Riwayat Hasil Tes Psikotes
class RiwayatPsikotesItem {
  final int id;
  final String title;
  final String dateTime;
  final int score;
  final int maxScore;
  final int durationMinutes;
  final String categoryTitle;
  final String categorySubtitle;
  final String resultDescription;
  final String moduleTag;

  const RiwayatPsikotesItem({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.score,
    this.maxScore = 100,
    this.durationMinutes = 30,
    required this.categoryTitle,
    required this.categorySubtitle,
    this.resultDescription = '',
    this.moduleTag = 'Holland RIASEC',
  });

  static int _parseInt(dynamic v, int fallback) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static String _formatTimestamp(dynamic raw) {
    final text = raw?.toString().trim() ?? '';
    if (text.isEmpty) return 'Baru saja';
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return text;
    final local = parsed.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final m = months[local.month - 1];
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day} $m ${local.year}, $hh:$mm';
  }

  factory RiwayatPsikotesItem.fromApi(
    Map<String, dynamic> json, {
    String? fallbackTitle,
    String? fallbackTag,
    int fallbackDuration = 30,
  }) {
    final status = (json['status'] ?? 'selesai').toString();
    final hasil = (json['hasil'] ?? '').toString().trim();
    final desc = (json['result_description'] ?? '').toString().trim();
    final kategori = (json['kategori'] ?? fallbackTag ?? 'Psikotes').toString();
    final maxRaw = _parseInt(json['max_skor'], 100);
    return RiwayatPsikotesItem(
      id: _parseInt(json['id'], 0),
      title: (json['tes'] ?? json['test_judul'] ?? fallbackTitle ?? 'Tes Psikotes').toString(),
      dateTime: _formatTimestamp(json['finished_at'] ?? json['started_at']),
      score: _parseInt(json['total_skor'], 0),
      maxScore: maxRaw > 0 ? maxRaw : 100,
      durationMinutes: _parseInt(json['durasi_menit'], fallbackDuration),
      categoryTitle: hasil.isNotEmpty
          ? hasil
          : (status == 'sedang_dikerjakan' ? 'Sedang Dikerjakan' : 'Asesmen Selesai'),
      categorySubtitle: desc.isNotEmpty ? desc : kategori,
      resultDescription: desc,
      moduleTag: kategori,
    );
  }

  static List<RiwayatPsikotesItem> getDummyList() {
    return const [
      RiwayatPsikotesItem(
        id: 1,
        title: 'Tes Minat Karier ( Holland RIASEC )',
        dateTime: '20 Oktober 2026, 20:37 WIB',
        score: 88,
        maxScore: 100,
        categoryTitle: 'Investigatif - Realistik (IR)',
        categorySubtitle: 'Kecenderungan teknis & analitis',
        moduleTag: 'Holland RIASEC',
      ),
      RiwayatPsikotesItem(
        id: 2,
        title: 'Tes Minat Karier ( Holland RIASEC )',
        dateTime: '20 Oktober 2026, 20:37 WIB',
        score: 88,
        maxScore: 100,
        categoryTitle: 'Investigatif - Realistik (IR)',
        categorySubtitle: 'Kecenderungan teknis & analitis',
        moduleTag: 'Holland RIASEC',
      ),
      RiwayatPsikotesItem(
        id: 3,
        title: 'Tes Minat Karier ( Holland RIASEC )',
        dateTime: '20 Oktober 2026, 20:37 WIB',
        score: 88,
        maxScore: 100,
        categoryTitle: 'Investigatif - Realistik (IR)',
        categorySubtitle: 'Kecenderungan teknis & analitis',
        moduleTag: 'Holland RIASEC',
      ),
      RiwayatPsikotesItem(
        id: 4,
        title: 'Tes Ketahanan Kerja ( Kraepelin )',
        dateTime: '15 Oktober 2026, 14:15 WIB',
        score: 92,
        maxScore: 100,
        categoryTitle: 'Taraf Ketelitian: Sangat Baik (A)',
        categorySubtitle: 'Konsistensi kerja stabil & fokus tinggi',
        moduleTag: 'Kraepelin',
      ),
      RiwayatPsikotesItem(
        id: 5,
        title: 'Tes Kemampuan Numerik ( Matdas )',
        dateTime: '08 Oktober 2026, 10:20 WIB',
        score: 85,
        maxScore: 100,
        categoryTitle: 'Logika & Aritmetika Unggul',
        categorySubtitle: 'Kemampuan analisis kuantitatif baik',
        moduleTag: 'Matdas',
      ),
    ];
  }
}

/// Halaman Riwayat Psikotes TALENTA
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class RiwayatPsikotesPage extends StatefulWidget {
  final VoidCallback? onBack;
  final Function(int)? onNavigateToTab;

  const RiwayatPsikotesPage({
    super.key,
    this.onBack,
    this.onNavigateToTab,
  });

  @override
  State<RiwayatPsikotesPage> createState() => _RiwayatPsikotesPageState();
}

class _RiwayatPsikotesPageState extends State<RiwayatPsikotesPage> {
  List<RiwayatPsikotesItem> _historyList = RiwayatPsikotesItem.getDummyList();
  bool _isLoading = false;
  int _activeNavIndex = 3; // Default tab: Tes Psikotes (Index 3)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadHistory());
  }

  Future<void> _loadHistory() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    if (token == null || token.isEmpty) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      final rows = await auth!.service.fetchPsikotesHistory(token);
      if (!mounted) return;
      setState(() {
        _historyList = rows.map((e) => RiwayatPsikotesItem.fromApi(e)).toList();
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildHistoryList(),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  /// 1. Header: Judul "Riwayat Psikotes" dan Subjudul
  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (Navigator.of(context).canPop() || widget.onBack != null)
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 2),
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                if (widget.onBack != null) {
                  widget.onBack!();
                } else {
                  Navigator.maybePop(context);
                }
              },
              icon: const Icon(
                Icons.chevron_left_rounded,
                size: 32,
                color: Color(0xFF111827),
              ),
              splashRadius: 24,
              tooltip: 'Kembali',
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riwayat Psikotes',
                style: AppFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Lihat hasil tes psikotes yang pernah kamu kerjakan.',
                style: AppFonts.inter(
                  fontSize: 13.5,
                  color: const Color(0xFF4B5563),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 2. Daftar Kartu Riwayat Hasil Asesmen
  Widget _buildHistoryList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_historyList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        ),
        child: Column(
          children: [
            const Icon(Icons.history_rounded, size: 36, color: Color(0xFF9CA3AF)),
            const SizedBox(height: 10),
            Text(
              'Belum ada riwayat pengerjaan tes psikotes.',
              textAlign: TextAlign.center,
              style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF6B7280)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _historyList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return _buildHistoryCard(_historyList[index]);
      },
    );
  }

  /// Kartu Riwayat Satuan Sesuai Mockup Referensi
  Widget _buildHistoryCard(RiwayatPsikotesItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Atas: Judul Tes, Waktu Pengerjaan, dan Ikon Modul Tes
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppFonts.inter(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 15,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            item.dateTime,
                            style: AppFonts.inter(
                              fontSize: 12.5,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _buildModuleIcon(),
            ],
          ),

          const SizedBox(height: 14),

          // Kotak Ringkasan Skor Akhir & Kategori Hasil
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                // Sisi Kiri: Skor Akhir (88/100)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Skor Akhir',
                      style: AppFonts.inter(
                        fontSize: 11.5,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${item.score}',
                          style: AppFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '/${item.maxScore}',
                          style: AppFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Garis Pemisah Vertikal
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  width: 1,
                  height: 32,
                  color: const Color(0xFFCBD5E1),
                ),

                // Sisi Kanan: Kategori Hasil & Subjudul
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kategori Hasil',
                        style: AppFonts.inter(
                          fontSize: 11.5,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.categoryTitle,
                        style: AppFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF111827),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.categorySubtitle,
                        style: AppFonts.inter(
                          fontSize: 11.5,
                          color: const Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              color: Color(0xFFE5E7EB),
              thickness: 1,
              height: 1,
            ),
          ),

          // Baris Bawah: Tautan "Lihat Detail Hasil" + Chevron Kanan
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailHasilPsikotesPage(
                    item: item,
                    onBack: () => Navigator.pop(context),
                  ),
                ),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lihat Detail Hasil',
                  style: AppFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2563EB),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFF2563EB),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Ikon Modul Tes (Kotak rounded dengan simbol tes kalkulasi + - x =)
  Widget _buildModuleIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF2F5BEA), width: 1.6),
          borderRadius: BorderRadius.circular(6),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 1.5),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  '+',
                  style: TextStyle(
                    color: Color(0xFF2F5BEA),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
                Text(
                  '−',
                  style: TextStyle(
                    color: Color(0xFF2F5BEA),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  '×',
                  style: TextStyle(
                    color: Color(0xFF2F5BEA),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
                Text(
                  '=',
                  style: TextStyle(
                    color: Color(0xFF2F5BEA),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Fixed Bottom Navigation Bar (5 Tab, Tes Psikotes Aktif)
  Widget _buildBottomNavigationBar() {
    const items = <_DetailNavTabItem>[
      _DetailNavTabItem(icon: Icons.home_outlined, label: 'Beranda'),
      _DetailNavTabItem(icon: Icons.explore_outlined, label: 'Lowongan'),
      _DetailNavTabItem(icon: Icons.business_outlined, label: 'Perusahaan'),
      _DetailNavTabItem(icon: Icons.assignment_turned_in_outlined, label: 'Tes Psikotes'),
      _DetailNavTabItem(icon: Icons.account_circle_outlined, label: 'Profil'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = _activeNavIndex == index;
              final color = isSelected ? const Color(0xFF0B1F9E) : const Color(0xFF8A8A8A);

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _activeNavIndex = index);
                    if (widget.onNavigateToTab != null) {
                      widget.onNavigateToTab!(index);
                    } else if (index != 3) {
                      Navigator.maybePop(context);
                    }
                  },
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 26,
                        color: color,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: AppFonts.inter(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DetailNavTabItem {
  final IconData icon;
  final String label;

  const _DetailNavTabItem({
    required this.icon,
    required this.label,
  });
}

