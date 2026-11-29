import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';
import 'riwayat_psikotes_page.dart';

/// Model Item Pembahasan Soal
class PembahasanSoalItem {
  final int number;
  final int totalQuestions;
  final String questionText;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final bool isSkipped;
  final String explanationTitle;
  final String explanationBody;
  final List<String> bulletPoints;
  final String conclusion;

  const PembahasanSoalItem({
    required this.number,
    this.totalQuestions = 45,
    required this.questionText,
    required this.userAnswer,
    required this.correctAnswer,
    this.isCorrect = true,
    this.isSkipped = false,
    required this.explanationTitle,
    required this.explanationBody,
    this.bulletPoints = const [],
    required this.conclusion,
  });

  static List<PembahasanSoalItem> getDummyList() {
    return const [
      PembahasanSoalItem(
        number: 1,
        totalQuestions: 45,
        questionText:
            'Sebuah deret angka memiliki pola: 3, 6, 12, 24, ... Berapakah angka berikutnya dalam deret tersebut?',
        userAnswer: 'D ( 48 )',
        correctAnswer: 'D ( 48 )',
        isCorrect: true,
        explanationTitle: 'Analisis Deret Geometri:',
        explanationBody:
            'Deret tersebut merupakan deret perkalian konstan dengan rasio pengali r = 2:',
        bulletPoints: [
          'U1 = 3',
          'U2 = 3 × 2 = 6',
          'U3 = 6 × 2 = 12',
          'U4 = 12 × 2 = 24',
          'U5 = 24 × 2 = 48',
        ],
        conclusion: 'Oleh karena itu, suku kelima yang benar adalah 48 (Opsi D).',
      ),
      PembahasanSoalItem(
        number: 2,
        totalQuestions: 45,
        questionText:
            'Jika semua programmer teliti dan beberapa programmer adalah desainer, maka kesimpulan yang paling valid adalah:',
        userAnswer: 'B ( Beberapa desainer adalah orang yang teliti )',
        correctAnswer: 'B ( Beberapa desainer adalah orang yang teliti )',
        isCorrect: true,
        explanationTitle: 'Silogisme Logika Kategorial:',
        explanationBody:
            'Semua programmer memiliki sifat teliti. Karena sebagian programmer juga merangkap desainer, maka desainer tersebut pasti memiliki sifat teliti:',
        bulletPoints: [
          'Premis Mayor: Semua P adalah T',
          'Premis Minor: Beberapa P adalah D',
          'Konklusi: Beberapa D adalah T',
        ],
        conclusion: 'Kesimpulan logis yang sah adalah beberapa desainer teliti (Opsi B).',
      ),
      PembahasanSoalItem(
        number: 3,
        totalQuestions: 45,
        questionText:
            'Manakah lingkungan kerja yang paling mencerminkan tipe minat Realistic (R) menurut teori Holland?',
        userAnswer: 'A ( Bengkel teknis atau laboratorium otomasi perangkat keras )',
        correctAnswer: 'A ( Bengkel teknis atau laboratorium otomasi perangkat keras )',
        isCorrect: true,
        explanationTitle: 'Karakteristik Tipe Holland Realistic:',
        explanationBody:
            'Individu dengan kecenderungan Realistic lebih menyukai aktivitas praktis yang melibatkan objek konkret, mesin, atau peralatan:',
        bulletPoints: [
          'Fokus: Objek fisik, alat, dan mekanika',
          'Kelebihan: Ketangkasan teknis dan problem-solving konkret',
        ],
        conclusion: 'Lingkungan bengkel atau lab otomasi adalah representasi ideal tipe R.',
      ),
    ];
  }
}

/// Halaman Detail Hasil Psikotes TALENTA
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class DetailHasilPsikotesPage extends StatefulWidget {
  final RiwayatPsikotesItem? item;
  final VoidCallback? onBack;
  final Function(int)? onNavigateToTab;

  const DetailHasilPsikotesPage({
    super.key,
    this.item,
    this.onBack,
    this.onNavigateToTab,
  });

  @override
  State<DetailHasilPsikotesPage> createState() => _DetailHasilPsikotesPageState();
}

class _DetailHasilPsikotesPageState extends State<DetailHasilPsikotesPage> {
  late final RiwayatPsikotesItem _item;
  late final List<PembahasanSoalItem> _pembahasanList;
  String _selectedFilter = 'Semua (45)';
  int _activeNavIndex = 3; // Default Tab: Tes Psikotes (Index 3)

  // Map state accordion pembahasan (index -> isExpanded)
  final Map<int, bool> _expandedMap = {0: true};

  @override
  void initState() {
    super.initState();
    _item = widget.item ?? RiwayatPsikotesItem.getDummyList().first;
    _pembahasanList = PembahasanSoalItem.getDummyList();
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
          child: Column(
            children: [
              _buildAppBar(),
              _buildSubHeader(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildScoreSummaryCard(),
                      const SizedBox(height: 22),
                      _buildAccuracySection(),
                      const SizedBox(height: 20),
                      _buildStatusFilterChips(),
                      const SizedBox(height: 22),
                      _buildPembahasanSection(),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
              _buildBottomNavigationBar(),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. App Bar (Chevron Kiri, Judul "Detail Hasil Psikotes", Subjudul Modul)
  Widget _buildAppBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 8, right: 16, top: 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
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
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detail Hasil Psikotes',
                  style: AppFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _item.title,
                  style: AppFonts.inter(
                    fontSize: 12.5,
                    color: const Color(0xFF4B5563),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Baris Tanggal & Durasi Pengerjaan di Bawah App Bar
  Widget _buildSubHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 15,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(width: 5),
              Text(
                _item.dateTime,
                style: AppFonts.inter(
                  fontSize: 12.5,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          Text(
            'Durasi : 38 Menit',
            style: AppFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2563EB),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Kartu Skor Akhir Evaluasi (Benchmark bar & analisis naratif)
  Widget _buildScoreSummaryCard() {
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
          // Header Skor & Badge Kategori
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SKOR AKHIR EVALUASI',
                style: AppFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF6B7280),
                  letterSpacing: 0.3,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Sangat Baik',
                  style: AppFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Nilai Skor
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${_item.score}',
                style: AppFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF111827),
                ),
              ),
              Text(
                '/${_item.maxScore}',
                style: AppFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Horizontal Progress Benchmark Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: (_item.score / _item.maxScore).clamp(0.0, 1.0),
                backgroundColor: const Color(0xFFE5E7EB),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Label Benchmark (Standar, Pencapaian, Maks)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Standar: 65',
                style: AppFonts.inter(fontSize: 11, color: const Color(0xFF6B7280)),
              ),
              Text(
                'Pencapaian: ${_item.score}%',
                style: AppFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2563EB),
                ),
              ),
              Text(
                'Maks: ${_item.maxScore}',
                style: AppFonts.inter(fontSize: 11, color: const Color(0xFF6B7280)),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: Color(0xFFE5E7EB), thickness: 1, height: 1),
          ),

          // Analisis Ringkas
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildModuleIcon(),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Logika Analitis & Numerik Kuat (Kategori Tinggi)',
                  style: AppFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'Peserta memiliki kapabilitas prima dalam mengidentifikasi pola hubungan abstrak, memecahkan silogisme deduktif, dan menghitung estimasi kuantitatif secara cepat dan akurat di bawah tekanan waktu.',
            style: AppFonts.inter(
              fontSize: 12.5,
              color: const Color(0xFF4B5563),
              height: 1.48,
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Section Statistik Akurasi (4 Kotak Statistik 2x2)
  Widget _buildAccuracySection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Statistik Akurasi',
              style: AppFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
            Text(
              '45 Soal',
              style: AppFonts.inter(
                fontSize: 12.5,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Baris 1: Jawaban Benar & Jawaban Salah
        Row(
          children: [
            Expanded(
              child: _buildAccuracyCard(
                icon: Icons.check_circle_outline_rounded,
                iconBg: const Color(0xFFDEF7EC),
                iconColor: const Color(0xFF0E9F6E),
                title: 'Jawaban Benar',
                count: '40',
                badgeText: 'Soal',
                badgeColor: const Color(0xFF0E9F6E),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAccuracyCard(
                icon: Icons.close_rounded,
                iconBg: const Color(0xFFFDE8E8),
                iconColor: const Color(0xFFE02424),
                title: 'Jawaban Salah',
                count: '5',
                badgeText: 'Soal',
                badgeColor: const Color(0xFFE02424),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Baris 2: Dilewati & Total Semua Soal
        Row(
          children: [
            Expanded(
              child: _buildAccuracyCard(
                icon: Icons.remove_rounded,
                iconBg: const Color(0xFFF3F4F6),
                iconColor: const Color(0xFF6B7280),
                title: 'Dilewati / Kosong',
                count: '0',
                badgeText: 'Soal',
                badgeColor: const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAccuracyCard(
                icon: Icons.description_outlined,
                iconBg: const Color(0xFFEEF2FF),
                iconColor: const Color(0xFF2563EB),
                title: 'Total Semua Soal',
                count: '45',
                badgeText: 'Soal',
                badgeColor: const Color(0xFF2563EB),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccuracyCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String count,
    required String badgeText,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.inter(
                    fontSize: 11.5,
                    color: const Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      count,
                      style: AppFonts.inter(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      badgeText,
                      style: AppFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Filter Berdasarkan Status (Pill horizontal)
  Widget _buildStatusFilterChips() {
    final filters = ['Semua (45)', 'Benar (40)', 'Salah (5)', 'Dilewati (0)'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filter Berdasarkan Status',
          style: AppFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: filters.map((f) {
              final isSelected = _selectedFilter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => setState(() => _selectedFilter = f),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF0A2090) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF0A2090) : const Color(0xFFE5E7EB),
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      f,
                      style: AppFonts.inter(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : const Color(0xFF374151),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// 5. Section Pembahasan Jawaban
  Widget _buildPembahasanSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pembahasan Jawaban',
          style: AppFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Menampilkan 45 Soal',
          style: AppFonts.inter(
            fontSize: 12,
            color: const Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(_pembahasanList.length, (index) {
          final item = _pembahasanList[index];
          final isExpanded = _expandedMap[index] ?? false;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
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
                  // Baris Atas: Nomor Soal & Badge Benar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${item.number}',
                              style: AppFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF111827),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Soal ${item.number} dari ${item.totalQuestions}',
                            style: AppFonts.inter(
                              fontSize: 12.5,
                              color: const Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDEF7EC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 14,
                              color: Color(0xFF0E9F6E),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Benar',
                              style: AppFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0E9F6E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Teks Pertanyaan
                  Text(
                    item.questionText,
                    style: AppFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111827),
                      height: 1.42,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Kotak Jawaban Kamu
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3FAF7),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF84E1BC), width: 1),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: Color(0xFF0E9F6E),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Jawaban Kamu : ${item.userAnswer}',
                            style: AppFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF03543F),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Header Pembahasan Lengkap (Accordion Toggle)
                  InkWell(
                    onTap: () {
                      setState(() {
                        _expandedMap[index] = !isExpanded;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pembahasan Lengkap',
                          style: AppFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: const Color(0xFF2563EB),
                          size: 24,
                        ),
                      ],
                    ),
                  ),

                  // Isi Pembahasan Accordion
                  if (isExpanded) ...[
                    const SizedBox(height: 12),
                    Text(
                      item.explanationTitle,
                      style: AppFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.explanationBody,
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        color: const Color(0xFF4B5563),
                        height: 1.45,
                      ),
                    ),
                    if (item.bulletPoints.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...item.bulletPoints.map(
                        (bp) => Padding(
                          padding: const EdgeInsets.only(left: 6, bottom: 4),
                          child: Text(
                            '•  $bp',
                            style: AppFonts.inter(
                              fontSize: 12.5,
                              color: const Color(0xFF374151),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      item.conclusion,
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        color: const Color(0xFF4B5563),
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  /// Ikon Modul Tes
  Widget _buildModuleIcon() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF2F5BEA), width: 1.5),
          borderRadius: BorderRadius.circular(5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('+', style: TextStyle(color: Color(0xFF2F5BEA), fontSize: 8, fontWeight: FontWeight.bold, height: 1)),
                Text('−', style: TextStyle(color: Color(0xFF2F5BEA), fontSize: 8, fontWeight: FontWeight.bold, height: 1)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('×', style: TextStyle(color: Color(0xFF2F5BEA), fontSize: 8, fontWeight: FontWeight.bold, height: 1)),
                Text('=', style: TextStyle(color: Color(0xFF2F5BEA), fontSize: 8, fontWeight: FontWeight.bold, height: 1)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 6. Fixed Bottom Navigation Bar (5 Tab, Tes Psikotes Aktif)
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

