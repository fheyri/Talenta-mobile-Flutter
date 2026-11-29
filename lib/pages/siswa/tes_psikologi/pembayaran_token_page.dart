import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../core/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/api_exception.dart';

class PembayaranTokenPage extends StatefulWidget {
  final int? packageId;
  final int addedTokens;
  final int totalPrice;
  final String packageName;
  final ValueChanged<int>? onPaymentSuccess;

  const PembayaranTokenPage({
    super.key,
    this.packageId,
    required this.addedTokens,
    required this.totalPrice,
    required this.packageName,
    this.onPaymentSuccess,
  });

  @override
  State<PembayaranTokenPage> createState() => _PembayaranTokenPageState();
}

class _PembayaranTokenPageState extends State<PembayaranTokenPage> {
  String _selectedMethod = 'qris';
  int _secondsLeft = 86399; // 23h 59m 59s
  Timer? _timer;
  bool _isChecking = false;
  bool _hasServerOrder = false;

  late String _orderId =
      'TLT-TOKEN-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
  final String _vaNumber = '8271089234819234';

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _createOrderIfAuthenticated());
  }

  Future<void> _createOrderIfAuthenticated() async {
    if (!mounted || widget.packageId == null) return;
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    if (token == null || token.isEmpty) return;

    try {
      final order = await auth!.service.purchaseTokenPackage(
        token: token,
        packageId: widget.packageId!,
      );
      if (!mounted) return;
      final serverOrderId = order['order_id']?.toString();
      if (serverOrderId != null && serverOrderId.isNotEmpty) {
        setState(() {
          _orderId = serverOrderId;
          _hasServerOrder = true;
        });
      }
    } catch (_) {}
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        if (mounted) setState(() => _secondsLeft--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _formatRupiah(int val) {
    final s = val.toString();
    final buffer = StringBuffer('Rp ');
    final len = s.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label berhasil disalin ke papan klip'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _completePayment() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    final auth = context.read<AuthProvider?>();
    final token = auth?.token;

    if (token != null && token.isNotEmpty && widget.packageId != null) {
      try {
        if (!_hasServerOrder) {
          final order = await auth!.service.purchaseTokenPackage(
            token: token,
            packageId: widget.packageId!,
          );
          final serverOrderId = order['order_id']?.toString();
          if (serverOrderId != null && serverOrderId.isNotEmpty) {
            _orderId = serverOrderId;
            _hasServerOrder = true;
          }
        }

        final confirm = await auth!.service.confirmSandboxTokenPurchase(
          token: token,
          orderId: _orderId,
          paymentType: _selectedMethod,
        );
        final remoteBalance = (confirm['token_balance'] as num?)?.toInt();
        if (remoteBalance != null) {
          await auth.updateTokenBalance(remoteBalance);
        }
        if (!mounted) return;
        setState(() => _isChecking = false);
        widget.onPaymentSuccess?.call(widget.addedTokens);
        _showSuccessPaymentDialog();
        return;
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _isChecking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
        return;
      } catch (_) {
        if (!mounted) return;
        setState(() => _isChecking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengonfirmasi pembayaran ke server.'),
            backgroundColor: Color(0xFFDC2626),
          ),
        );
        return;
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isChecking = false);
    widget.onPaymentSuccess?.call(widget.addedTokens);
    _showSuccessPaymentDialog();
  }

  void _showSuccessPaymentDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: Color(0xFF16A34A), size: 36),
            ),
            const SizedBox(height: 16),
            Text(
              'Pembayaran Berhasil!',
              style: AppFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
            ),
            const SizedBox(height: 8),
            Text(
              '+${widget.addedTokens} Token psikotes telah ditambahkan ke akunmu.',
              textAlign: TextAlign.center,
              style: AppFonts.inter(fontSize: 13, color: const Color(0xFF475569)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop(true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Mulai Tes Sekarang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Text(
          'Pembayaran Token',
          style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timer Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, color: Color(0xFFDC2626), size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selesaikan Pembayaran Dalam',
                          style: AppFonts.inter(fontSize: 12, color: const Color(0xFF7F1D1D)),
                        ),
                        Text(
                          _formatTimer(_secondsLeft),
                          style: AppFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFFDC2626)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Ringkasan Pesanan
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('No. Pesanan', style: AppFonts.inter(fontSize: 12.5, color: const Color(0xFF64748B))),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Text(
                                _orderId,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => _copyToClipboard(_orderId, 'No. Pesanan'),
                              borderRadius: BorderRadius.circular(6),
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Icon(Icons.copy_rounded, size: 15, color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0xFFF1F5F9)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.packageName, style: AppFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B))),
                          const SizedBox(height: 2),
                          Text('${widget.addedTokens} Token Ujian Psikotes', style: AppFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
                        ],
                      ),
                      Text(
                        _formatRupiah(widget.totalPrice),
                        style: AppFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Pilihan Metode Pembayaran
            Text(
              'Pilih Metode Pembayaran',
              style: AppFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
            ),
            const SizedBox(height: 10),

            _buildMethodOption('qris', 'QRIS (Semua E-Wallet & Bank)', Icons.qr_code_scanner_rounded),
            const SizedBox(height: 8),
            _buildMethodOption('bca', 'BCA Virtual Account', Icons.account_balance_rounded),
            const SizedBox(height: 8),
            _buildMethodOption('mandiri', 'Mandiri Virtual Account', Icons.account_balance_wallet_rounded),

            const SizedBox(height: 18),

            // Instruksi Bayar
            if (_selectedMethod == 'qris') ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Pindai QRIS Menggunakan Aplikasi Bank / E-Wallet',
                      textAlign: TextAlign.center,
                      style: AppFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w500, color: const Color(0xFF475569)),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: 180,
                      height: 180,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
                      ),
                      child: Center(
                        child: Icon(Icons.qr_code_2_rounded, size: 150, color: Colors.blueGrey.shade800),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Mendukung GoPay, OVO, Dana, ShopeePay, BCA, Livin, dll.',
                      textAlign: TextAlign.center,
                      style: AppFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nomor Virtual Account', style: AppFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_vaNumber, style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: const Color(0xFF0F172A))),
                        TextButton(
                          onPressed: () => _copyToClipboard(_vaNumber, 'Nomor VA'),
                          child: const Text('Salin', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isChecking ? null : _completePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.royalNavy,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: _isChecking
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        'Konfirmasi Pembayaran Selesai',
                        style: AppFonts.inter(fontSize: 14.5, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodOption(String id, String label, IconData icon) {
    final isSelected = _selectedMethod == id;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : const Color(0xFF64748B), size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppFonts.inter(
                  fontSize: 13.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : const Color(0xFF1E293B),
                ),
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

