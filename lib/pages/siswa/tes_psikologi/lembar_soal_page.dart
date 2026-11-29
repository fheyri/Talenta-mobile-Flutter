import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/psikotes_module_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/api_exception.dart';
import 'detail_hasil_psikotes_page.dart';
import 'riwayat_psikotes_page.dart';

/// Item Soal untuk Lembar Ujian Psikotes
class LembarSoalItem {
  final int id;
  final int number;
  final String questionText;
  final String hintText;
  final List<String> options;
  final List<String> optionLabels;
  final List<int> optionIds;

  const LembarSoalItem({
    required this.id,
    required this.number,
    required this.questionText,
    this.hintText =
        'Pilihlah salah satu respons yang paling merefleksikan kecenderungan sikap Anda sehari-hari.',
    this.options = const [
      'Sangat Tidak Sesuai',
      'Tidak Sesuai',
      'Ragu Ragu / Netral',
      'Sesuai',
      'Sangat Sesuai',
    ],
    this.optionLabels = const ['A', 'B', 'C', 'D', 'E'],
    this.optionIds = const [],
  });
}

/// Halaman Pengerjaan Kuis / Lembar Soal Tes Psikotes TALENTA
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class LembarSoalPage extends StatefulWidget {
  final PsikotesModuleModel? module;
  final VoidCallback? onFinished;
  final Map<String, dynamic>? attemptData;

  const LembarSoalPage({
    super.key,
    this.module,
    this.onFinished,
    this.attemptData,
  });

  @override
  State<LembarSoalPage> createState() => _LembarSoalPageState();
}

class _LembarSoalPageState extends State<LembarSoalPage> {
  late final PsikotesModuleModel _module;
  late final List<LembarSoalItem> _questions;

  // Index soal aktif
  int _currentIndex = 14;

  // Map jawaban pengguna: index_soal -> index_opsi (0..n)
  final Map<int, int> _answers = {};
  final Map<int, Future<void>> _savingFutures = {};

  // Set nomor soal yang ditandai ragu-ragu
  final Set<int> _flaggedIndices = {};

  // Timer pengerjaan
  Timer? _countdownTimer;
  int _remainingSeconds = 24 * 60;
  int? _attemptId;
  bool _isRemoteMode = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _module = widget.module ?? PsikotesModuleModel.getDummyList().first;
    final attempt = widget.attemptData;
    if (attempt != null && attempt['questions'] is List) {
      _isRemoteMode = true;
      _attemptId = (attempt['id'] as num?)?.toInt();
      _initQuestionsFromAttempt(attempt);
    } else {
      _initQuestions();
      _initInitialAnswers();
    }
    _startTimer();
  }

  void _initQuestionsFromAttempt(Map<String, dynamic> attempt) {
    final rawQuestions = (attempt['questions'] as List).whereType<Map>().toList();
    final savedMap = attempt['jawaban_tersimpan'] is Map
        ? Map<String, dynamic>.from(attempt['jawaban_tersimpan'] as Map)
        : <String, dynamic>{};

    const labels = ['A', 'B', 'C', 'D', 'E', 'F'];
    final items = <LembarSoalItem>[];

    for (int i = 0; i < rawQuestions.length; i++) {
      final q = Map<String, dynamic>.from(rawQuestions[i]);
      final qId = (q['id'] as num?)?.toInt() ?? (i + 1);
      final rawOptions = (q['options'] as List? ?? const []).whereType<Map>().toList();
      final optTexts = <String>[];
      final optIds = <int>[];
      final optLabels = <String>[];

      for (int j = 0; j < rawOptions.length; j++) {
        final opt = Map<String, dynamic>.from(rawOptions[j]);
        optTexts.add((opt['teks'] ?? '').toString());
        optIds.add((opt['id'] as num?)?.toInt() ?? (j + 1));
        optLabels.add(j < labels.length ? labels[j] : '${j + 1}');
      }

      items.add(
        LembarSoalItem(
          id: qId,
          number: (q['urutan'] as num?)?.toInt() ?? (i + 1),
          questionText: (q['pertanyaan'] ?? '').toString(),
          hintText: 'Pilih salah satu jawaban yang paling sesuai.',
          options: optTexts,
          optionLabels: optLabels,
          optionIds: optIds,
        ),
      );

      final savedOptId = (savedMap['$qId'] as num?)?.toInt();
      if (savedOptId != null) {
        final optIdx = optIds.indexOf(savedOptId);
        if (optIdx >= 0) {
          _answers[i] = optIdx;
        }
      }
    }

    _questions = items;
    _currentIndex = 0;
    final sisaDetik = (attempt['sisa_detik'] as num?)?.toInt();
    _remainingSeconds = (sisaDetik != null && sisaDetik > 0)
        ? sisaDetik
        : (_module.durationMinutes * 60);
  }

  void _initQuestions() {
    final questionsList = <LembarSoalItem>[];
    const dummyStatements = [
      'Saya lebih suka bekerja dengan data, tabel, dan angka yang terstruktur rapi.',
      'Saya menikmati merancang ide kreatif baru atau konsep visual yang orisinal.',
      'Saya senang membantu orang lain menyelesaikan masalah pribadi atau akademis mereka.',
      'Saya tertantang untuk memimpin tim dan meyakinkan orang lain terhadap ide saya.',
      'Saya terbiasa mengikuti petunjuk kerja yang jelas dan mematuhi jadwal secara disiplin.',
      'Saya tertarik memperbaiki alat elektronik, mesin, atau perangkat mekanis yang rusak.',
      'Saya suka bereksperimen dengan teknologi baru dan memprogram logika sistem.',
      'Saya merasa nyaman berbicara di depan banyak orang saat presentasi proyek.',
      'Saya lebih memilih bekerja mandiri dengan fokus penuh dibanding dalam kelompok besar.',
      'Saya suka mengatur arsip dokumen dan mencatat detail keuangan secara sistematis.',
      'Saya senang melakukan penelitian lapangan dan mengamati fenomena secara langsung.',
      'Saya mudah mengekspresikan perasaan dan gagasan melalui tulisan atau desain.',
      'Saya antusias membangun jaringan relasi baru dalam kegiatan organisasi atau bisnis.',
      'Saya teliti memeriksa kembali pekerjaan untuk memastikan tidak ada kesalahan kecil.',
      // Soal ke-15 (index 14) persis sesuai teks screenshot:
      'Saya lebih menikmati menganalisis masalah teknis yang rumit dan mencari solusi sistematis daripada mengelola pekerjaan administratif rutin.',
    ];

    for (int i = 0; i < _module.totalQuestions; i++) {
      final text = i < dummyStatements.length
          ? dummyStatements[i]
          : 'Pernyataan $i: Saya cenderung menyukai tugas yang memerlukan konsentrasi tinggi dan pemikiran logis mendalam.';

      questionsList.add(
        LembarSoalItem(
          id: i + 1,
          number: i + 1,
          questionText: text,
        ),
      );
    }
    _questions = questionsList;
  }

  void _initInitialAnswers() {
    // Sesuai screenshot: 14 soal pertama sudah terjawab, dan soal ke-15 opsi 'D' (Sesuai) terpilih
    for (int i = 0; i < 14; i++) {
      _answers[i] = (i % 4) + 1; // dummy opsi A..E
    }
    _answers[14] = 3; // Opsi D (Sesuai)
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
        _onTimeOut();
      }
    });
  }

  void _onTimeOut() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Waktu Telah Habis',
          style: AppFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFDC2626),
          ),
        ),
        content: Text(
          'Sesi pengerjaan tes telah berakhir. Seluruh jawaban Anda yang tersimpan akan dikumpulkan secara otomatis.',
          style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF4B5563), height: 1.45),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _finishAndSubmitTest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2090),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Kumpulkan Sekarang', style: AppFonts.inter(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _onSelectOption(int optionIndex) {
    setState(() {
      _answers[_currentIndex] = optionIndex;
    });

    if (_isRemoteMode && _attemptId != null && _currentIndex < _questions.length) {
      final q = _questions[_currentIndex];
      if (optionIndex >= 0 && optionIndex < q.optionIds.length) {
        final auth = context.read<AuthProvider?>();
        final token = auth?.token;
        if (token != null && token.isNotEmpty) {
          final future = auth!.service
              .submitPsikotesAnswer(
                token: token,
                attemptId: _attemptId!,
                questionId: q.id,
                optionId: q.optionIds[optionIndex],
              )
              .then((_) {})
              .catchError((_) {});
          _savingFutures[q.id] = future;
        }
      }
    }
  }

  void _toggleFlagCurrent() {
    setState(() {
      if (_flaggedIndices.contains(_currentIndex)) {
        _flaggedIndices.remove(_currentIndex);
      } else {
        _flaggedIndices.add(_currentIndex);
      }
    });
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _goToNext() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _confirmFinishTest();
    }
  }

  void _jumpToQuestion(int index) {
    setState(() {
      _currentIndex = index;
    });
    Navigator.pop(context);
  }

  void _handleExit() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Keluar dari Tes?',
          style: AppFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        content: Text(
          'Progres jawaban Anda saat ini akan tetap tersimpan selama sesi masih berlaku. Apakah Anda yakin ingin kembali?',
          style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF4B5563), height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Lanjutkan Tes',
              style: AppFonts.inter(
                color: const Color(0xFF0A2090),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Keluar', style: AppFonts.inter(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _confirmFinishTest() {
    final answered = _answers.length;
    final total = _questions.length;
    final unanswered = total - answered;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Kumpulkan Lembar Jawaban?',
          style: AppFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Periksa ringkasan pengerjaan tes Anda sebelum mengirim:',
              style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF4B5563)),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Soal Terjawab', style: AppFonts.inter(fontSize: 13, color: const Color(0xFF111827))),
                Text('$answered / $total', style: AppFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Belum Terjawab', style: AppFonts.inter(fontSize: 13, color: const Color(0xFF111827))),
                Text('$unanswered', style: AppFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: unanswered > 0 ? const Color(0xFFDC2626) : const Color(0xFF10B981))),
              ],
            ),
            if (_flaggedIndices.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Ditandai Ragu-ragu', style: AppFonts.inter(fontSize: 13, color: const Color(0xFF111827))),
                  Text('${_flaggedIndices.length}', style: AppFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFF59E0B))),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Periksa Lagi',
              style: AppFonts.inter(
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _finishAndSubmitTest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2090),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Kumpulkan', style: AppFonts.inter(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _finishAndSubmitTest() async {
    if (_isSubmitting) return;

    if (_isRemoteMode && _attemptId != null) {
      final auth = context.read<AuthProvider?>();
      final token = auth?.token;
      if (token != null && token.isNotEmpty) {
        setState(() => _isSubmitting = true);
        try {
          if (_savingFutures.isNotEmpty) {
            await Future.wait(_savingFutures.values);
          }
          final result = await auth!.service.submitPsikotes(
            token: token,
            attemptId: _attemptId!,
          );
          if (result['token_balance'] != null) {
            await auth.updateTokenBalance((result['token_balance'] as num).toInt());
          }
          if (!mounted) return;
          setState(() => _isSubmitting = false);
          _countdownTimer?.cancel();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Jawaban ${_module.title} berhasil dikumpulkan!',
                style: AppFonts.inter(fontSize: 13, color: Colors.white),
              ),
              backgroundColor: const Color(0xFF10B981),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );

          if (widget.onFinished != null) {
            widget.onFinished!();
          } else {
            final summaryItem = RiwayatPsikotesItem.fromApi(
              result,
              fallbackTitle: _module.title,
              fallbackTag: _module.tag,
              fallbackDuration: _module.durationMinutes,
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => DetailHasilPsikotesPage(
                  item: summaryItem,
                  attemptDetail: result,
                  onBack: () => Navigator.pop(context),
                ),
              ),
            );
          }
          return;
        } on ApiException catch (e) {
          if (!mounted) return;
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message),
              backgroundColor: const Color(0xFFDC2626),
            ),
          );
          return;
        } catch (_) {
          if (!mounted) return;
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal mengirim jawaban tes. Periksa koneksi Anda.'),
              backgroundColor: Color(0xFFDC2626),
            ),
          );
          return;
        }
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Jawaban ${_module.title} berhasil dikumpulkan!',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF10B981),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (widget.onFinished != null) {
      widget.onFinished!();
    } else {
      Navigator.pop(context);
    }
  }

  void _showNumberGridModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar Nomor Soal',
                      style: AppFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    Text(
                      '${_answers.length} dari ${_questions.length} Terjawab',
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Legend
                Row(
                  children: [
                    _buildLegendItem(const Color(0xFF0A2090), 'Terjawab'),
                    const SizedBox(width: 14),
                    _buildLegendItem(const Color(0xFFE5E7EB), 'Belum', textColor: const Color(0xFF6B7280)),
                    const SizedBox(width: 14),
                    _buildLegendItem(const Color(0xFFF59E0B), 'Ragu-ragu'),
                  ],
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.48,
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.15,
                    ),
                    itemCount: _questions.length,
                    itemBuilder: (context, index) {
                      final isAnswered = _answers.containsKey(index);
                      final isFlagged = _flaggedIndices.contains(index);
                      final isCurrent = index == _currentIndex;

                      Color bgColor = Colors.white;
                      Color textColor = const Color(0xFF111827);
                      Border border = Border.all(color: const Color(0xFFE5E7EB), width: 1.2);

                      if (isAnswered) {
                        bgColor = const Color(0xFF0A2090);
                        textColor = Colors.white;
                        border = Border.all(color: const Color(0xFF0A2090), width: 1.2);
                      }
                      if (isFlagged) {
                        bgColor = const Color(0xFFFEF3C7);
                        textColor = const Color(0xFFB45309);
                        border = Border.all(color: const Color(0xFFF59E0B), width: 1.2);
                      }
                      if (isCurrent) {
                        border = Border.all(color: const Color(0xFF2563EB), width: 2.2);
                      }

                      return InkWell(
                        onTap: () => _jumpToQuestion(index),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: border,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${index + 1}',
                            style: AppFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(Color color, String label, {Color? textColor}) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppFonts.inter(
            fontSize: 11.5,
            color: textColor ?? const Color(0xFF374151),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.quiz_outlined, size: 48, color: Color(0xFF9CA3AF)),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada daftar soal untuk tes ini.',
                    textAlign: TextAlign.center,
                    style: AppFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final currentQuestion = _questions[_currentIndex];
    final selectedOption = _answers[_currentIndex];
    final isFlagged = _flaggedIndices.contains(_currentIndex);

    final answeredCount = _answers.length;
    final totalCount = _questions.length;
    final unansweredCount = totalCount - answeredCount;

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
              _buildProgressSection(answeredCount, unansweredCount, totalCount),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildQuestionCard(currentQuestion, isFlagged),
                      const SizedBox(height: 16),
                      _buildOptionsList(currentQuestion, selectedOption),
                      const SizedBox(height: 24),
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

  /// 1. App Bar (Chevron Kiri, Judul "Tes Minat & Karier", Pill Timer di Kanan)
  Widget _buildAppBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _handleExit,
            icon: const Icon(
              Icons.chevron_left_rounded,
              size: 32,
              color: Color(0xFF111827),
            ),
            splashRadius: 24,
            tooltip: 'Kembali',
          ),
          Expanded(
            child: Text(
              _module.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.inter(
                fontSize: 17.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _formatTimer(_remainingSeconds),
              style: AppFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Progress Section (Soal X dari Y, X Terjawab • Y Belum, Progress Bar)
  Widget _buildProgressSection(int answered, int unanswered, int total) {
    final progressFactor = (_currentIndex + 1) / total;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Soal ${_currentIndex + 1} ',
                      style: AppFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    TextSpan(
                      text: 'dari $total',
                      style: AppFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Text(
                    '$answered Terjawab',
                    style: AppFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  Text(
                    ' • ',
                    style: AppFonts.inter(
                      fontSize: 12.5,
                      color: const Color(0xFFD1D5DB),
                    ),
                  ),
                  Text(
                    '$unanswered Belum',
                    style: AppFonts.inter(
                      fontSize: 12.5,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: progressFactor.clamp(0.0, 1.0),
                backgroundColor: const Color(0xFFEEF2FF),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Kartu Pertanyaan (Teks Soal, Flag Bookmark, Instruksi Kecil)
  Widget _buildQuestionCard(LembarSoalItem item, bool isFlagged) {
    return Container(
      width: double.infinity,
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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 24), // Spacer penyeimbang
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: _toggleFlagCurrent,
                icon: Icon(
                  isFlagged ? Icons.flag_rounded : Icons.flag_outlined,
                  size: 24,
                  color: isFlagged ? const Color(0xFFF59E0B) : const Color(0xFF9CA3AF),
                ),
                tooltip: isFlagged ? 'Hapus tanda ragu' : 'Tandai ragu-ragu',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.questionText,
            style: AppFonts.inter(
              fontSize: 17.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
              height: 1.42,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            item.hintText,
            style: AppFonts.inter(
              fontSize: 12.5,
              color: const Color(0xFF6B7280),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Daftar Opsi Pilihan Ganda (A s/d E)
  Widget _buildOptionsList(LembarSoalItem item, int? selectedOption) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: item.options.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final label = item.optionLabels[index];
        final text = item.options[index];
        final isSelected = selectedOption == index;

        return InkWell(
          onTap: () => _onSelectOption(index),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFF0A2090) : const Color(0xFFE5E7EB),
                width: isSelected ? 1.8 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.015),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Box Huruf Opsi (A, B, C, D, E)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF0A2090) : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: AppFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : const Color(0xFF111827),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Teks Pilihan Jawaban
                Expanded(
                  child: Text(
                    text,
                    style: AppFonts.inter(
                      fontSize: 14.5,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ),
                // Indikator Radio / Centang
                if (isSelected)
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 22,
                    color: Color(0xFF0A2090),
                  )
                else
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFD1D5DB), width: 1.5),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 5. Fixed Bottom Navigation Bar (Sebelumnya, No. 14, Selanjutnya)
  Widget _buildBottomNavigationBar() {
    final isFirstQuestion = _currentIndex == 0;
    final isLastQuestion = _currentIndex == _questions.length - 1;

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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Tombol Sebelumnya
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: isFirstQuestion ? null : _goToPrevious,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF111827),
                      disabledForegroundColor: const Color(0xFF9CA3AF),
                      side: BorderSide(
                        color: isFirstQuestion ? const Color(0xFFE5E7EB) : const Color(0xFFCBD5E1),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.chevron_left_rounded, size: 22),
                        const SizedBox(width: 4),
                        Text(
                          'Sebelumnya',
                          style: AppFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Tombol Nomor Soal (No. 14) -> Buka modal grid nomor
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: InkWell(
                    onTap: _showNumberGridModal,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.format_list_bulleted_rounded,
                            size: 18,
                            color: Color(0xFF111827),
                          ),
                          const SizedBox(width: 6),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No.',
                                style: AppFonts.inter(
                                  fontSize: 10.5,
                                  color: const Color(0xFF111827),
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                '${_currentIndex + 1}',
                                style: AppFonts.inter(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Tombol Selanjutnya / Selesai
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _goToNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A2090),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isLastQuestion ? 'Selesai' : 'Selanjutnya',
                          style: AppFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, size: 22, color: Colors.white),
                      ],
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
}

