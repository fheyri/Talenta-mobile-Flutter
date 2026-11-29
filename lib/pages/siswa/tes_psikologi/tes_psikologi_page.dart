import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/psikotes_module_model.dart';
import '../../../providers/auth_provider.dart';
import 'beli_token_page.dart';
import 'detail_soal_page.dart';
import 'riwayat_psikotes_page.dart';

/// Halaman Tes Psikotes (Tab 4 TALENTA)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class TesPsikologiPage extends StatefulWidget {
  const TesPsikologiPage({super.key});

  @override
  State<TesPsikologiPage> createState() => _TesPsikologiPageState();
}

class _TesPsikologiPageState extends State<TesPsikologiPage> {
  int _tokenBalance = 10; // Fallback guest mode
  bool _isLoading = false;
  bool _hasRemoteData = false;

  List<PsikotesModuleModel> _modules = PsikotesModuleModel.getDummyList();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _openDetailSoal(PsikotesModuleModel module) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailSoalPage(
          module: module,
          initialTokenBalance: _tokenBalance,
          onTokenUpdated: (newBal) {
            if (mounted) {
              setState(() => _tokenBalance = newBal);
            }
            context.read<AuthProvider?>()?.updateTokenBalance(newBal);
          },
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
    await _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider?>();
    if (auth?.user != null) {
      setState(() => _tokenBalance = auth!.user!.tokenBalance);
    }
    final token = auth?.token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final results = await Future.wait<dynamic>([
        auth!.service.fetchTokenBalance(token),
        auth.service.fetchPsikotes(token: token).catchError((_) => _modules),
      ]);
      if (!mounted) return;
      final remoteBalance = results[0] as int?;
      final fetchedModules = results[1] as List<PsikotesModuleModel>;
      setState(() {
        if (remoteBalance != null) {
          _tokenBalance = remoteBalance;
        }
        _modules = fetchedModules;
        _hasRemoteData = true;
        _isLoading = false;
      });
      if (remoteBalance != null) {
        await auth.updateTokenBalance(remoteBalance);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showBeliTokenSheet() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BeliTokenPage(
          currentBalance: _tokenBalance,
          onBalanceUpdated: (newBal) {
            if (mounted) {
              setState(() => _tokenBalance = newBal);
            }
            context.read<AuthProvider?>()?.updateTokenBalance(newBal);
          },
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
    await _loadData();
  }

  void _showRiwayatHasil() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RiwayatPsikotesPage(),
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
                _buildTokenCard(),
                const SizedBox(height: 26),
                _buildModulesSectionHeader(),
                const SizedBox(height: 16),
                _buildModulesList(),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 1. Top Header: Judul "Tes Psikotes" dan Subjudul
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tes Psikotes',
          style: AppFonts.inter(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Kenali Potensi dan Kemampuan Dirimu',
          style: AppFonts.inter(
            fontSize: 13.5,
            color: const Color(0xFF4B5563),
          ),
        ),
      ],
    );
  }

  /// 2. Kartu "Token Saya" dengan Icon Bintang & Tombol "Beli Token"
  Widget _buildTokenCard() {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 370;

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
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sisi Kiri: Kotak Ikon Bintang + Info Saldo Token
          Expanded(
            child: Row(
              children: [
                Container(
                  width: compact ? 40 : 48,
                  height: compact ? 40 : 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A2090),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.all(compact ? 6 : 8),
                  child: Image.asset(
                    'assets/images/token_star_icon.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.stars_rounded,
                      color: Colors.white,
                      size: compact ? 24 : 28,
                    ),
                  ),
                ),
                SizedBox(width: compact ? 10 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Token Saya',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_tokenBalance',
                              style: AppFonts.inter(
                                fontSize: compact ? 20 : 24,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Token',
                              maxLines: 1,
                              style: AppFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Sisi Kanan: Tombol Pill "Beli Token"
          InkWell(
            onTap: _showBeliTokenSheet,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 7 : 8,
              ),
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
                      fontSize: compact ? 11.5 : 12.5,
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

  /// 3. Header Section "Daftar Modul Tes" dan Tautan "Riwayat Hasil"
  Widget _buildModulesSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Daftar Modul Tes',
            style: AppFonts.inter(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
            ),
          ),
        ),
        InkWell(
          onTap: _showRiwayatHasil,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              'Riwayat Hasil',
              style: AppFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2563EB),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 4. Daftar Kartu Modul Tes
  Widget _buildModulesList() {
    if (_isLoading && !_hasRemoteData) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_modules.isEmpty) {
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
            const Icon(Icons.quiz_outlined, size: 36, color: Color(0xFF9CA3AF)),
            const SizedBox(height: 10),
            Text(
              'Belum ada modul tes psikotes aktif saat ini.',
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
      itemCount: _modules.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return _buildModuleCard(_modules[index]);
      },
    );
  }

  /// Kartu Modul Tes Satuan Sesuai Mockup Referensi
  Widget _buildModuleCard(PsikotesModuleModel module) {
    return InkWell(
      onTap: () => _openDetailSoal(module),
      borderRadius: BorderRadius.circular(14),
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
            // Baris Atas: Ikon Modul + Judul + Durasi
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildModuleIcon(),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title,
                        style: AppFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF111827),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            module.duration,
                            style: AppFonts.inter(
                              fontSize: 12.5,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Paragraf Deskripsi
            Text(
              module.description,
              style: AppFonts.inter(
                fontSize: 13.5,
                color: const Color(0xFF4B5563),
                height: 1.45,
              ),
            ),

            const SizedBox(height: 12),

            // Chip Token (Pill biru muda: "2 TOKEN" atau "GRATIS")
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
              decoration: BoxDecoration(
                color: module.sisaGratis > 0 || module.tokenCost == 0
                    ? const Color(0xFFECFDF5)
                    : const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                module.sisaGratis > 0
                    ? 'GRATIS (${module.sisaGratis}x)'
                    : module.tokenCost == 0
                        ? 'GRATIS'
                        : '${module.tokenCost} TOKEN',
                style: AppFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: module.sisaGratis > 0 || module.tokenCost == 0
                      ? const Color(0xFF047857)
                      : const Color(0xFF2563EB),
                  letterSpacing: 0.3,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Tombol Penuh: "Mulai Sekarang ➔"
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => _openDetailSoal(module),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A2090),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Mulai Sekarang',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.inter(
                          fontSize: 15,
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
          ],
        ),
      ),
    );
  }

  /// Ikon Modul Tes (Kotak rounded dengan simbol tes kalkulasi + - x =)
  Widget _buildModuleIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF2F5BEA), width: 1.8),
          borderRadius: BorderRadius.circular(7),
        ),
        padding: const EdgeInsets.all(2),
        child: const FittedBox(
          fit: BoxFit.contain,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    '+',
                    style: TextStyle(
                      color: Color(0xFF2F5BEA),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                  SizedBox(width: 2),
                  Text(
                    '−',
                    style: TextStyle(
                      color: Color(0xFF2F5BEA),
                      fontSize: 10,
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
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                  SizedBox(width: 2),
                  Text(
                    '=',
                    style: TextStyle(
                      color: Color(0xFF2F5BEA),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
