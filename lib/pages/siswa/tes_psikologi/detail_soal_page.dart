import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/psikotes_module_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/api_exception.dart';
import 'beli_token_page.dart';
import 'lembar_soal_page.dart';

/// Halaman Detail Soal Tes Psikotes TALENTA
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class DetailSoalPage extends StatefulWidget {
  final PsikotesModuleModel? module;
  final int initialTokenBalance;
  final ValueChanged<int>? onTokenUpdated;
  final VoidCallback? onBack;

  const DetailSoalPage({
    super.key,
    this.module,
    this.initialTokenBalance = 10,
    this.onTokenUpdated,
    this.onBack,
  });

  @override
  State<DetailSoalPage> createState() => _DetailSoalPageState();
}

class _DetailSoalPageState extends State<DetailSoalPage> {
  late PsikotesModuleModel _module;
  late int _tokenBalance;
  int _activeNavIndex = 3; // Default tab: Tes Psikotes (Index 3)
  bool _isStarting = false;

  @override
  void initState() {
    super.initState();
    _tokenBalance = widget.initialTokenBalance;
    _module = widget.module ?? PsikotesModuleModel.getDummyList().first;
  }

  void _handleShare() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tautan modul ${_module.title} berhasil disalin!',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0B1F9E),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _showBeliTokenSheet() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BeliTokenPage(
          currentBalance: _tokenBalance,
          onBalanceUpdated: (newBal) {
            if (mounted) {
              setState(() {
                _tokenBalance = newBal;
              });
            }
            widget.onTokenUpdated?.call(newBal);
          },
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
    final auth = mounted ? context.read<AuthProvider?>() : null;
    if (auth?.token != null && auth!.token!.isNotEmpty) {
      final freshBalance = await auth.service.fetchTokenBalance(auth.token!);
      if (mounted && freshBalance != null) {
        setState(() => _tokenBalance = freshBalance);
        await auth.updateTokenBalance(freshBalance);
        widget.onTokenUpdated?.call(freshBalance);
      }
    }
  }

  Future<void> _handleStartTest() async {
    if (_isStarting) return;

    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    final bool isFree = _module.sisaGratis > 0 || _module.tokenCost == 0;

    if (token == null || token.isEmpty) {
      if (!isFree && _tokenBalance < _module.tokenCost) {
        _showInsufficientTokenSnack('Saldo token tidak mencukupi untuk memulai tes ini.');
        return;
      }

      final usedTokens = isFree ? 0 : _module.tokenCost;
      setState(() {
        _tokenBalance -= usedTokens;
      });
      widget.onTokenUpdated?.call(_tokenBalance);
      _showStartSessionDialog(usedTokens: usedTokens);
      return;
    }

    setState(() => _isStarting = true);
    try {
      final attemptData = await auth!.service.startPsikotes(
        token: token,
        testId: _module.id,
      );
      if (!mounted) return;

      final usedTokens = (attemptData['token_used'] as num?)?.toInt() ?? 0;
      final remoteBalance =
          (attemptData['token_balance'] as num?)?.toInt() ?? (_tokenBalance - usedTokens);
      setState(() {
        _isStarting = false;
        _tokenBalance = remoteBalance;
      });
      await auth.updateTokenBalance(remoteBalance);
      widget.onTokenUpdated?.call(remoteBalance);

      if (!mounted) return;
      _showStartSessionDialog(usedTokens: usedTokens, attemptData: attemptData);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isStarting = false);
      if (e.statusCode == 402) {
        _showInsufficientTokenSnack(e.message);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: const Color(0xFFDC2626),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isStarting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memulai sesi tes psikotes. Silakan coba lagi.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  void _showInsufficientTokenSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFDC2626),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Beli Token',
          textColor: Colors.white,
          onPressed: _showBeliTokenSheet,
        ),
      ),
    );
  }

  void _showStartSessionDialog({
    required int usedTokens,
    Map<String, dynamic>? attemptData,
  }) {
    final tokenNote = usedTokens > 0
        ? 'Berhasil menggunakan $usedTokens token untuk modul ${_module.title}.'
        : 'Sesi gratis untuk modul ${_module.title} berhasil dimulai tanpa memotong token.';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Sesi Tes Dimulai',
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
              tokenNote,
              style: AppFonts.inter(fontSize: 14, color: const Color(0xFF374151), height: 1.4),
            ),
            const SizedBox(height: 12),
            Text(
              'Waktu pengerjaan ${_module.duration} dimulai sekarang. Semoga berhasil!',
              style: AppFonts.inter(fontSize: 13, color: const Color(0xFF6B7280)),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LembarSoalPage(
                    module: _module,
                    attemptData: attemptData,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2090),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Masuk Lembar Soal', style: AppFonts.inter(fontWeight: FontWeight.w600)),
          ),
        ],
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
        backgroundColor: const Color(0xFFF9FAFB),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModuleDetailCard(),
                      const SizedBox(height: 18),
                      _buildTokenCard(),
                      const SizedBox(height: 18),
                      _buildInstructionsCard(),
                      const SizedBox(height: 24),
                      _buildActionArea(),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  /// 1. App Bar (Chevron Kiri, Judul "Detail Soal", Ikon Share di Kanan)
  Widget _buildAppBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          Text(
            'Detail Soal',
            style: AppFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF111827),
            ),
          ),
          IconButton(
            onPressed: _handleShare,
            icon: const Icon(
              Icons.share_outlined,
              size: 24,
              color: Color(0xFF111827),
            ),
            splashRadius: 24,
            tooltip: 'Bagikan',
          ),
        ],
      ),
    );
  }

  /// 2. Kartu Detail Modul Tes (Tag, Judul, Deskripsi, 3 Kotak Statistik)
  Widget _buildModuleDetailCard() {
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
          // Tag Kategori Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4.5),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _module.tag,
              style: AppFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2563EB),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Judul Modul Tes
          Text(
            _module.title,
            style: AppFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
            ),
          ),

          const SizedBox(height: 10),

          // Paragraf Deskripsi
          Text(
            _module.description,
            style: AppFonts.inter(
              fontSize: 13.5,
              color: const Color(0xFF4B5563),
              height: 1.48,
            ),
          ),

          const SizedBox(height: 18),

          // 3 Kotak Statistik Berdampingan
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.access_time_rounded,
                  value: _module.duration,
                  label: 'Durasi Waktu',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.quiz_outlined,
                  value: '${_module.totalQuestions} Soal',
                  label: 'Pertanyaan',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.article_outlined,
                  value: _module.testFormat,
                  label: 'Format Tes',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 24,
            color: const Color(0xFF2563EB),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppFonts.inter(
              fontSize: 11,
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 3. Kartu "Token Saya"
  Widget _buildTokenCard() {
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
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A2090),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  'assets/images/token_star_icon.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.stars_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Token Saya',
                    style: AppFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$_tokenBalance',
                        style: AppFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Token',
                        style: AppFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          InkWell(
            onTap: _showBeliTokenSheet,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    size: 16,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Beli Token',
                    style: AppFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Kartu "Petunjuk Pengerjaan"
  Widget _buildInstructionsCard() {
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
          // Header Petunjuk
          Row(
            children: [
              const Icon(
                Icons.feed_outlined,
                size: 22,
                color: Color(0xFF2563EB),
              ),
              const SizedBox(width: 8),
              Text(
                'Petunjuk Pengerjaan',
                style: AppFonts.inter(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Daftar Langkah Petunjuk Nomor
          ...List.generate(_module.instructions.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0A2090),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: AppFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _module.instructions[index],
                      style: AppFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF374151),
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 4),

          // Tips Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '💡',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Tips : ',
                          style: AppFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        TextSpan(
                          text: _module.tips,
                          style: AppFonts.inter(
                            fontSize: 12.5,
                            color: const Color(0xFF4B5563),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 5. Area Aksi Tombol Mulai & Info Saldo
  Widget _buildActionArea() {
    final bool isFree = _module.sisaGratis > 0 || _module.tokenCost == 0;
    final bool isSufficient = isFree || _tokenBalance >= _module.tokenCost;
    final String buttonText = _module.sisaGratis > 0
        ? 'Mulai Sekarang ( Gratis - Sisa ${_module.sisaGratis}x )'
        : _module.tokenCost == 0
            ? 'Mulai Sekarang ( Gratis )'
            : 'Mulai Sekarang ( Gunakan ${_module.tokenCost} Token )';

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isStarting ? null : _handleStartTest,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2090),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: _isStarting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          buttonText,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isFree
              ? 'Jatah tes gratis tersedia tanpa memotong saldo token Anda'
              : isSufficient
                  ? 'Saldo token Anda mencukupi (Tersedia $_tokenBalance Token)'
                  : 'Saldo token Anda tidak mencukupi (Tersedia $_tokenBalance Token)',
          style: AppFonts.inter(
            fontSize: 12,
            color: isSufficient ? const Color(0xFF6B7280) : const Color(0xFFDC2626),
            fontWeight: isSufficient ? FontWeight.normal : FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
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
                    if (index != 3) {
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

