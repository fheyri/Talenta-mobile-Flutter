import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../providers/auth_provider.dart';
import 'pembayaran_token_page.dart';

/// Model Paket Pembelian Token
class TokenPackageOption {
  final String id;
  final String title;
  final String subtitle;
  final int price;
  final int totalTokens;
  final List<Map<String, String>> breakdown;
  final bool isCustom;

  const TokenPackageOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.totalTokens,
    this.breakdown = const [],
    this.isCustom = false,
  });
}

/// Halaman Beli Token TALENTA
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class BeliTokenPage extends StatefulWidget {
  final int currentBalance;
  final ValueChanged<int>? onBalanceUpdated;
  final VoidCallback? onBack;
  final Function(int)? onNavigateToTab;

  const BeliTokenPage({
    super.key,
    this.currentBalance = 10,
    this.onBalanceUpdated,
    this.onBack,
    this.onNavigateToTab,
  });

  @override
  State<BeliTokenPage> createState() => _BeliTokenPageState();
}

class _BeliTokenPageState extends State<BeliTokenPage> {
  late int _tokenBalance;
  String _selectedPackageId = 'siap_kerja'; // Default terpilih sesuai screenshot
  int _customTokenCount = 1;

  late final List<TokenPackageOption> _presetPackages;

  @override
  void initState() {
    super.initState();
    final savedUserBalance = context.read<AuthProvider?>()?.user?.tokenBalance;
    _tokenBalance = (savedUserBalance != null && savedUserBalance > widget.currentBalance)
        ? savedUserBalance
        : widget.currentBalance;

    _presetPackages = const [
      TokenPackageOption(
        id: 'siap_kerja',
        title: 'Paket Siap Kerja',
        subtitle: 'Latihan Inti untuk pemahaman dunia kerja',
        price: 50000,
        totalTokens: 18,
        breakdown: [
          {'name': 'Tes Minat Karier ( Holland RIASEC )', 'token': '6 Token'},
          {'name': 'Tes Minat Karier (Random)', 'token': '6 Token'},
          {'name': 'Tes Minat Karier (Arvin)', 'token': '6 Token'},
        ],
      ),
      TokenPackageOption(
        id: 'percobaan',
        title: 'Paket Percobaan',
        subtitle: 'Latihan Inti untuk pemahaman dunia kerja',
        price: 5000,
        totalTokens: 3,
        breakdown: [
          {'name': 'Tes Minat Karier ( Holland RIASEC )', 'token': '1 Token'},
          {'name': 'Tes Minat Karier (Random)', 'token': '1 Token'},
          {'name': 'Tes Minat Karier (Arvin)', 'token': '1 Token'},
        ],
      ),
    ];
  }

  int get _selectedPrice {
    if (_selectedPackageId == 'kustom') {
      return _customTokenCount * 1500;
    }
    final pkg = _presetPackages.firstWhere((p) => p.id == _selectedPackageId, orElse: () => _presetPackages.first);
    return pkg.price;
  }

  int get _selectedTokens {
    if (_selectedPackageId == 'kustom') {
      return _customTokenCount;
    }
    final pkg = _presetPackages.firstWhere((p) => p.id == _selectedPackageId, orElse: () => _presetPackages.first);
    return pkg.totalTokens;
  }

  String _formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }
    return 'Rp. ${buffer.toString().split('').reversed.join('')}';
  }

  void _handleShare() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tautan pembelian token TALENTA berhasil disalin!',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0B1F9E),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String get _selectedPackageName {
    if (_selectedPackageId == 'kustom') {
      return 'Paket Kustom ($_customTokenCount Token)';
    }
    final pkg = _presetPackages.firstWhere(
      (p) => p.id == _selectedPackageId,
      orElse: () => _presetPackages.first,
    );
    return pkg.title;
  }

  void _handleCheckout() {
    final addedTokens = _selectedTokens;
    final totalPrice = _selectedPrice;
    final packageName = _selectedPackageName;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PembayaranTokenPage(
          addedTokens: addedTokens,
          totalPrice: totalPrice,
          packageName: packageName,
          onPaymentSuccess: (tokens) {
            setState(() {
              _tokenBalance += tokens;
            });
            context.read<AuthProvider?>()?.updateTokenBalance(_tokenBalance);
            if (widget.onBalanceUpdated != null) {
              widget.onBalanceUpdated!(_tokenBalance);
            }
          },
        ),
      ),
    );
  }

  void _showCustomTokenPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                Text(
                  'Pilih Jumlah Token',
                  style: AppFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List.generate(10, (index) {
                    final count = index + 1;
                    final isCurrent = _customTokenCount == count;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _customTokenCount = count;
                          _selectedPackageId = 'kustom';
                        });
                        Navigator.pop(ctx);
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFF0A2090) : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$count Token',
                          style: AppFonts.inter(
                            fontSize: 13,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                            color: isCurrent ? Colors.white : const Color(0xFF111827),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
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
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTokenCard(),
                      const SizedBox(height: 18),
                      _buildPaketSiapKerjaCard(),
                      const SizedBox(height: 16),
                      _buildPaketPercobaanCard(),
                      const SizedBox(height: 16),
                      _buildKustomTokenCard(),
                      const SizedBox(height: 24),
                      _buildRingkasanSection(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              _buildStickyCheckoutBar(),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. App Bar (Chevron Kiri, Judul "Beli Token", Ikon Share di Kanan)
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
            'Beli Token',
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

  /// 2. Kartu "Token Saya"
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
          Container(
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
        ],
      ),
    );
  }

  /// 3. Kartu Paket Siap Kerja (Selected di Mockup)
  Widget _buildPaketSiapKerjaCard() {
    final pkg = _presetPackages[0];
    final isSelected = _selectedPackageId == pkg.id;

    return InkWell(
      onTap: () => setState(() => _selectedPackageId = pkg.id),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF9FAFF) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF5B86E5) : const Color(0xFFE5E7EB),
            width: isSelected ? 1.6 : 1.2,
          ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            pkg.title,
                            style: AppFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A2090),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Dipilih',
                                style: AppFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pkg.subtitle,
                        style: AppFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatRupiah(pkg.price),
                  style: AppFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...pkg.breakdown.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item['name']!,
                        style: AppFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF111827),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      item['token']!,
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// 4. Kartu Paket Percobaan (Unselected di Mockup)
  Widget _buildPaketPercobaanCard() {
    final pkg = _presetPackages[1];
    final isSelected = _selectedPackageId == pkg.id;

    return InkWell(
      onTap: () => setState(() => _selectedPackageId = pkg.id),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF9FAFF) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF5B86E5) : const Color(0xFFE5E7EB),
            width: isSelected ? 1.6 : 1.2,
          ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            pkg.title,
                            style: AppFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A2090),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Dipilih',
                                style: AppFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pkg.subtitle,
                        style: AppFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatRupiah(pkg.price),
                  style: AppFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...pkg.breakdown.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item['name']!,
                        style: AppFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF111827),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      item['token']!,
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// 5. Kartu Kustom Token
  Widget _buildKustomTokenCard() {
    final isSelected = _selectedPackageId == 'kustom';

    return InkWell(
      onTap: () => setState(() => _selectedPackageId = 'kustom'),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF9FAFF) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF5B86E5) : const Color(0xFFE5E7EB),
            width: isSelected ? 1.6 : 1.2,
          ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Kustom Token',
                            style: AppFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A2090),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Dipilih',
                                style: AppFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Atur Jumlah Token Sesuai Kebutuhan',
                        style: AppFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatRupiah(_customTokenCount * 1500),
                  style: AppFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jumlah Token',
                  style: AppFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
                InkWell(
                  onTap: _showCustomTokenPicker,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_customTokenCount Token',
                          style: AppFonts.inter(
                            fontSize: 12.5,
                            color: const Color(0xFF374151),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.unfold_more_rounded,
                          size: 16,
                          color: Color(0xFF6B7280),
                        ),
                      ],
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

  /// 6. Section Ringkasan Pesanan & Total Bayar
  Widget _buildRingkasanSection() {
    final priceStr = _formatRupiah(_selectedPrice);
    final tokensStr = '$_selectedTokens Token';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan',
          style: AppFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Harga Pesanan',
              style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF4B5563)),
            ),
            Text(
              priceStr,
              style: AppFonts.inter(fontSize: 13.5, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jumlah Token Didapat',
              style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF4B5563)),
            ),
            Text(
              tokensStr,
              style: AppFonts.inter(fontSize: 13.5, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(color: Color(0xFFE5E7EB), thickness: 1, height: 1),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Bayar',
              style: AppFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
            Text(
              priceStr,
              style: AppFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 7. Action Button "Lanjut Bayar" & Syarat Ketentuan
  Widget _buildActionArea() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _handleCheckout,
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
                Text(
                  'Lanjut Bayar',
                  style: AppFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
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
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            Text(
              'Dengan Melanjutkan pembayaran, kamu menyetujui ',
              style: AppFonts.inter(fontSize: 11.5, color: const Color(0xFF6B7280)),
            ),
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Membuka Syarat & Ketentuan Layanan TALENTA'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: Text(
                'Syarat & Ketentuan',
                style: AppFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2563EB),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 8. Sticky Bottom Checkout Bar ("Lanjut Bayar")
  Widget _buildStickyCheckoutBar() {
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: _buildActionArea(),
        ),
      ),
    );
  }
}

