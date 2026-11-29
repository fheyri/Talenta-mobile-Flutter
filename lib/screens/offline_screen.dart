import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_config.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/server_config_dialog.dart';

/// Tampil saat token tersimpan tetapi server tidak terjangkau.
class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});

  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final savedUser = auth.user;

    return Scaffold(
      appBar: Navigator.of(context).canPop()
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.navy),
                onPressed: () => Navigator.of(context).pop(),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            )
          : null,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: AppColors.hint),
              const SizedBox(height: 16),
              const Text(
                'Tidak bisa terhubung ke server',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              if (savedUser != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Sesi akun tersimpan: ${savedUser.name} (${savedUser.email})',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Server tujuan: ${AppConfig.baseUrl}\nPeriksa jaringan Wi-Fi atau ubah IP server jika IP laptop berubah.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.read<AuthProvider>().bootstrap(),
                child: const Text('Coba Lagi'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final updated = await showServerConfigDialog(context);
                  if (updated && context.mounted) {
                    setState(() {});
                    context.read<AuthProvider>().bootstrap();
                  }
                },
                icon: const Icon(Icons.dns_outlined, size: 18),
                label: const Text('Atur IP Server'),
              ),
              if (savedUser != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () =>
                      context.read<AuthProvider>().continueOfflineSession(),
                  child: const Text('Lanjutkan dengan Akun Tersimpan'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
