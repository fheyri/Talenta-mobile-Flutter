import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/job_feed_provider.dart';
import 'screens/home_placeholder.dart';
import 'screens/offline_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/token_storage.dart';
import 'widgets/splash_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await AppConfig.init(TokenStorage());
  // Jangan biarkan inisialisasi notifikasi/Firebase menahan aplikasi terlalu lama.
  try {
    await NotificationService.initialize().timeout(const Duration(seconds: 6));
  } catch (_) {}
  runApp(const TalentaApp());
}

class TalentaApp extends StatelessWidget {
  const TalentaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(), TokenStorage())..bootstrap(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, JobFeedProvider>(
          create: (_) => JobFeedProvider(AuthService()),
          update: (_, auth, feed) {
            final target = feed ?? JobFeedProvider(auth.service);
            target.updateAuthToken(auth.token);
            return target;
          },
        ),
      ],
      child: MaterialApp(
        title: 'TALENTA',
        navigatorKey: NotificationService.navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const AuthGate(),
      ),
    );
  }
}

/// Menentukan halaman awal berdasarkan status login pengguna.
/// Menampilkan initial SplashView selama beberapa detik terlebih dahulu,
/// lalu beralih mulus ke HomePlaceholder (jika sudah login) atau Layar 1 SplashScreen ("Mulai").
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    this.splashDuration = const Duration(milliseconds: 2400),
  });

  final Duration splashDuration;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _minimumSplashElapsed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(NotificationService.requestPermissionAfterMount());
    });
    Future<void>.delayed(widget.splashDuration, () {
      if (mounted) {
        setState(() {
          _minimumSplashElapsed = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final status = auth.status;

    final Widget activeScreen;
    if (!_minimumSplashElapsed || status == AuthStatus.unknown) {
      activeScreen = const SplashView(key: ValueKey('initial_splash'));
    } else {
      switch (status) {
        case AuthStatus.unknown:
          activeScreen = const SplashView(key: ValueKey('initial_splash'));
        case AuthStatus.authenticated:
          activeScreen = const HomePlaceholder(key: ValueKey('home'));
        case AuthStatus.offline:
          activeScreen = const OfflineScreen(key: ValueKey('offline'));
        case AuthStatus.unauthenticated:
          activeScreen = const SplashScreen(key: ValueKey('onboarding_splash'));
      }
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 550),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: activeScreen,
    );
  }
}
