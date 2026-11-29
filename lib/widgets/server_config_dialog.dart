import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../core/app_config.dart';
import '../core/app_fonts.dart';
import '../core/app_theme.dart';
import '../providers/job_feed_provider.dart';
import '../services/token_storage.dart';

Future<bool> showServerConfigDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => const _ServerConfigDialog(),
  );
  return result == true;
}

class _ServerConfigDialog extends StatefulWidget {
  const _ServerConfigDialog();

  @override
  State<_ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends State<_ServerConfigDialog> {
  late final TextEditingController _controller;
  bool _testing = false;
  String? _statusMessage;
  bool _isSuccess = false;

  static const _presets = <Map<String, String>>[
    {'label': 'Hotspot Laptop (192.168.137.1)', 'ip': '192.168.137.1'},
    {'label': 'LAN / USB (172.20.1.10)', 'ip': '172.20.1.10'},
    {'label': 'Wi-Fi (192.168.1.21)', 'ip': '192.168.1.21'},
    {'label': 'Emulator (10.0.2.2)', 'ip': '10.0.2.2'},
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: AppConfig.baseUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _testAndSave() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _statusMessage = 'Masukkan alamat IP laptop atau URL server.';
        _isSuccess = false;
      });
      return;
    }

    final normalized = AppConfig.normalizeBaseUrl(raw);
    setState(() {
      _testing = true;
      _statusMessage = 'Menghubungkan ke $normalized ...';
      _isSuccess = false;
    });

    try {
      final res = await http
          .get(
            Uri.parse('$normalized/jobs'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 6));

      if (!mounted) return;
      if (res.statusCode == 200) {
        await AppConfig.setCustomBaseUrl(normalized, TokenStorage());
        if (!mounted) return;
        context.read<JobFeedProvider?>()?.refresh();
        setState(() {
          _testing = false;
          _isSuccess = true;
          _statusMessage = 'Terhubung ke server! Alamat tersimpan.';
        });
        await Future<void>.delayed(const Duration(milliseconds: 650));
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() {
          _testing = false;
          _isSuccess = false;
          _statusMessage =
              'Server merespons HTTP ${res.statusCode}. Pastikan MySQL dan Laravel aktif.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _isSuccess = false;
        _statusMessage =
            'Gagal terhubung ke $normalized. Pastikan Laravel (--host=0.0.0.0) menyala dan 1 jaringan.';
      });
    }
  }

  Future<void> _saveWithoutTest() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return;
    await AppConfig.setCustomBaseUrl(raw, TokenStorage());
    if (!mounted) return;
    context.read<JobFeedProvider?>()?.refresh();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        'Pengaturan Alamat Server',
        style: AppFonts.poppins(
          fontSize: 16.5,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Masukkan IP laptop (contoh: 192.168.137.1) jika laptop dan HP berada di jaringan yang sama.',
              style: AppFonts.inter(
                fontSize: 12,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              enabled: !_testing,
              style: AppFonts.inter(fontSize: 13),
              decoration: InputDecoration(
                labelText: 'IP Laptop / URL API',
                hintText: '192.168.137.1',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _presets.map((p) {
                return ActionChip(
                  label: Text(
                    p['label']!,
                    style: AppFonts.inter(fontSize: 11),
                  ),
                  onPressed: _testing
                      ? null
                      : () {
                          _controller.text = AppConfig.normalizeBaseUrl(p['ip']!);
                        },
                );
              }).toList(),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isSuccess
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _isSuccess
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFFFECACA),
                  ),
                ),
                child: Text(
                  _statusMessage!,
                  style: AppFonts.inter(
                    fontSize: 11.5,
                    color: _isSuccess ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _testing ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: _testing ? null : _saveWithoutTest,
          child: const Text('Simpan Saja'),
        ),
        ElevatedButton(
          onPressed: _testing ? null : _testAndSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: _testing
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Tes & Simpan'),
        ),
      ],
    );
  }
}

