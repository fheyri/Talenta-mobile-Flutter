import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:talenta_mobile/pages/alumni/alumni_main_page.dart';
import 'package:talenta_mobile/pages/siswa/dashboard/dashboard_page.dart';
import 'package:talenta_mobile/pages/siswa/peluang/detail_lowongan_page.dart';
import 'package:talenta_mobile/pages/siswa/peluang/peluang_page.dart';
import 'package:talenta_mobile/pages/siswa/perusahaan/detail_perusahaan_page.dart';
import 'package:talenta_mobile/pages/siswa/perusahaan/perusahaan_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/profil_page.dart';
import 'package:talenta_mobile/pages/siswa/siswa_main_page.dart';
import 'package:talenta_mobile/pages/siswa/tes_psikologi/tes_psikologi_page.dart';
import 'package:talenta_mobile/providers/auth_provider.dart';
import 'package:talenta_mobile/providers/job_feed_provider.dart';
import 'package:talenta_mobile/screens/auth/forgot_password_screen.dart';
import 'package:talenta_mobile/screens/auth/register_screen.dart';
import 'package:talenta_mobile/screens/login_screen.dart';
import 'package:talenta_mobile/screens/offline_screen.dart';
import 'package:talenta_mobile/screens/role_selection_screen.dart';
import 'package:talenta_mobile/screens/splash_screen.dart';
import 'package:talenta_mobile/services/auth_service.dart';
import 'package:talenta_mobile/services/token_storage.dart';
import 'package:talenta_mobile/widgets/splash_view.dart';

/// Menguji kelayakan tampilan pada beragam ukuran layar HP nyata tanpa menekan error overflow.
Future<void> pumpResponsiveScreen(
  WidgetTester tester,
  Widget child, {
  required Size size,
  FakeViewPadding padding = const FakeViewPadding(top: 32, bottom: 48),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.padding = padding;
  tester.view.viewPadding = padding;

  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetPadding();
    tester.view.resetViewPadding();
  });

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(), TokenStorage()),
        ),
        ChangeNotifierProvider(
          create: (_) => JobFeedProvider(AuthService()),
        ),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: EdgeInsets.fromLTRB(
              padding.left,
              padding.top,
              padding.right,
              padding.bottom,
            ),
            viewPadding: EdgeInsets.fromLTRB(
              padding.left,
              padding.top,
              padding.right,
              padding.bottom,
            ),
            textScaler: TextScaler.linear(textScale),
          ),
          child: child,
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  final screens = <String, Widget Function()>{
    'SplashView': () => const SplashView(),
    'SplashScreen': () => const SplashScreen(),
    'RoleSelectionScreen': () => const RoleSelectionScreen(),
    'LoginScreen': () => const LoginScreen(),
    'RegisterScreen': () => const RegisterScreen(),
    'ForgotPasswordScreen': () => const ForgotPasswordScreen(),
    'OfflineScreen': () => const OfflineScreen(),
    'SiswaMainPage': () => const SiswaMainPage(),
    'AlumniMainPage': () => const AlumniMainPage(),
    'DashboardPage': () => const DashboardPage(isActive: false),
    'PeluangPage': () => const PeluangPage(),
    'PerusahaanPage': () => const PerusahaanPage(),
    'DetailPerusahaanPage': () => const DetailPerusahaanPage(),
    'DetailLowonganPage': () => const DetailLowonganPage(),
    'TesPsikologiPage': () => const TesPsikologiPage(),
    'ProfilPage': () => const ProfilPage(),
  };

  final devices = <String, Size>{
    'compact_android_320x640': const Size(320, 640),
    'standard_android_360x780': const Size(360, 780),
    'large_android_412x915': const Size(412, 915),
    'foldable_tablet_720x960': const Size(720, 960),
  };

  for (final device in devices.entries) {
    for (final screen in screens.entries) {
      testWidgets('${screen.key} renders without overflow on ${device.key}', (tester) async {
        await pumpResponsiveScreen(
          tester,
          screen.value(),
          size: device.value,
          textScale: device.key == 'compact_android_320x640' ? 1.1 : 1.0,
        );
        expect(find.text('9:41'), findsNothing);
      });
    }
  }

  testWidgets('SiswaMainPage fills device width above 440dp (tablet 720dp)', (tester) async {
    await pumpResponsiveScreen(
      tester,
      const SiswaMainPage(),
      size: const Size(720, 960),
    );
    final dashboardSize = tester.getSize(find.byType(DashboardPage));
    expect(dashboardSize.width, 720.0);
  });
}

