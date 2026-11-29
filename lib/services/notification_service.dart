import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../firebase_options.dart';
import '../models/lowongan_model.dart';
import '../pages/siswa/peluang/detail_lowongan_page.dart';

/// Top-level background message handler sesuai standar Firebase
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {}
  debugPrint('[FCM Background] ID: ${message.messageId} | Title: ${message.notification?.title}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// GlobalKey untuk navigasi langsung ke DetailLowongan saat notifikasi diklik
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Channel Android dengan sound custom "notif_sound" dan importance Max.
  /// Memakai ID baru "lowongan_v2" agar cache channel lama yang tanpa suara ter-reset.
  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'lowongan_v2',
    'Lowongan Baru',
    description: 'Notifikasi lowongan pekerjaan baru TALENTA dengan suara custom.',
    importance: Importance.max,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('notif_sound'),
    audioAttributesUsage: AudioAttributesUsage.notification,
    enableVibration: true,
  );

  static const MethodChannel _audioChannel = MethodChannel('id.talenta/prefs');

  static bool _localInitialized = false;
  static final Map<int, LowonganModel> _notifiedJobs = {};

  /// Inisialisasi Notifikasi Lokal (selalu berjalan) & Firebase (opsional)
  static Future<void> initialize() async {
    if (!_isMobilePlatform) {
      debugPrint('[NotificationService] Skip FCM/LocalNotifications on non-mobile platform.');
      return;
    }

    // 1. Setup Notifikasi Lokal terlebih dahulu (tetap jalan walau Firebase belum dikonfigurasi)
    await _initLocalNotifications();

    // 2. Setup Firebase Messaging (opsional jika google-services.json sudah dipasang)
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint('[NotificationService] Firebase.initializeApp notice: $e');
      return;
    }

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await _requestPermissions();

      // Foreground Handler: Tampilkan via flutter_local_notifications dengan suara custom
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('[FCM Foreground] Pesan masuk: ${message.notification?.title}');
        final notification = message.notification;
        if (notification != null) {
          _localNotifications.show(
            notification.hashCode,
            notification.title ?? 'Lowongan Baru',
            notification.body ?? '',
            NotificationDetails(
              android: AndroidNotificationDetails(
                channel.id,
                channel.name,
                channelDescription: channel.description,
                importance: Importance.max,
                priority: Priority.high,
                playSound: true,
                sound: const RawResourceAndroidNotificationSound('notif_sound'),
                audioAttributesUsage: AudioAttributesUsage.notification,
                icon: '@mipmap/ic_launcher',
              ),
              iOS: const DarwinNotificationDetails(
                sound: 'notif_sound.wav',
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
              ),
            ),
            payload: jsonEncode(message.data),
          );
        }
      });

      // Background Click Handler
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('[FCM onMessageOpenedApp] Notifikasi diklik: ${message.data}');
        navigateToJobDetail(
          message.data['lowongan_id']?.toString(),
          title: message.data['title']?.toString(),
          company: message.data['company']?.toString(),
        );
      });

      // Terminated State Handler
      final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('[FCM getInitialMessage] Cold start dari notifikasi: ${initialMessage.data}');
        Future.delayed(const Duration(milliseconds: 1200), () {
          navigateToJobDetail(
            initialMessage.data['lowongan_id']?.toString(),
            title: initialMessage.data['title']?.toString(),
            company: initialMessage.data['company']?.toString(),
          );
        });
      }

      // Subscribe ke Topic 'lowongan_baru'
      try {
        await FirebaseMessaging.instance.subscribeToTopic('lowongan_baru');
        debugPrint('[FCM] Device berhasil subscribe ke topic: lowongan_baru');
      } catch (e) {
        debugPrint('[FCM] Subscribe topic notice: $e');
      }

      _setupTokenSync();
    } catch (e) {
      debugPrint('[NotificationService] Setup notice: $e');
    }
  }

  static Future<void> _initLocalNotifications() async {
    if (_localInitialized) return;
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.payload != null && response.payload!.isNotEmpty) {
            try {
              final data = jsonDecode(response.payload!) as Map<String, dynamic>;
              final idInt = int.tryParse(data['lowongan_id']?.toString() ?? '');
              final cachedJob = idInt != null ? _notifiedJobs[idInt] : null;
              if (cachedJob != null) {
                navigatorKey.currentState?.push(
                  MaterialPageRoute(
                    builder: (_) => DetailLowonganPage(lowongan: cachedJob),
                  ),
                );
                return;
              }
              navigateToJobDetail(
                data['lowongan_id']?.toString(),
                title: data['title']?.toString(),
                company: data['company']?.toString(),
              );
            } catch (e) {
              debugPrint('[NotificationService] Error parsing payload: $e');
            }
          }
        },
      );
      _localInitialized = true;

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        try {
          await androidPlugin.deleteNotificationChannel('lowongan_v1');
          await androidPlugin.deleteNotificationChannel('lowongan_default');
        } catch (_) {}
        try {
          await androidPlugin.createNotificationChannel(channel);
        } catch (e) {
          debugPrint('[NotificationService] createNotificationChannel notice: $e');
        }
      }
    } catch (e) {
      debugPrint('[NotificationService] Local init notice: $e');
    }
  }

  static bool _permissionRequestedAfterMount = false;

  /// Minta izin notifikasi Android 13+ setelah Activity aplikasi terpasang.
  static Future<void> requestPermissionAfterMount() async {
    if (!_isMobilePlatform || _permissionRequestedAfterMount) return;
    _permissionRequestedAfterMount = true;
    try {
      await _initLocalNotifications();
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('[NotificationService] requestPermissionAfterMount error: $e');
    }
  }

  /// Tampilkan notifikasi lokal dengan suara custom saat ada lowongan baru dari server.
  static Future<void> showNewJobNotification(LowonganModel job) async {
    if (!_isMobilePlatform) return;
    await _initLocalNotifications();
    _notifiedJobs[job.id] = job;

    final body = (job.pesanNotifikasi != null && job.pesanNotifikasi!.trim().isNotEmpty)
        ? job.pesanNotifikasi!.trim()
        : '${job.namaPerusahaan} membuka posisi ${job.judul}.';
    final payload = jsonEncode({
      'lowongan_id': job.id.toString(),
      'title': job.judul,
      'company': job.namaPerusahaan,
    });

    try {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      bool androidNotifEnabled = true;
      if (androidPlugin != null) {
        try {
          androidNotifEnabled = await androidPlugin.areNotificationsEnabled() ?? true;
          if (!androidNotifEnabled) {
            await androidPlugin.requestNotificationsPermission();
            androidNotifEnabled = await androidPlugin.areNotificationsEnabled() ?? false;
          }
        } catch (_) {}
      }

      if (!androidNotifEnabled) {
        try {
          await _audioChannel.invokeMethod('playNotifSound');
        } catch (_) {}
      }

      await _localNotifications.show(
        job.id,
        'Lowongan Baru: ${job.judul}',
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            sound: const RawResourceAndroidNotificationSound('notif_sound'),
            audioAttributesUsage: AudioAttributesUsage.notification,
            enableVibration: true,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(
            sound: 'notif_sound.wav',
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );
    } catch (e) {
      debugPrint('[NotificationService] Custom sound show failed, falling back to native player: $e');
      try {
        await _audioChannel.invokeMethod('playNotifSound');
      } catch (_) {}
      try {
        await _localNotifications.show(
          job.id,
          'Lowongan Baru: ${job.judul}',
          body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              'lowongan_silent_fallback',
              'Lowongan Baru',
              channelDescription: channel.description,
              importance: Importance.max,
              priority: Priority.high,
              playSound: false,
              icon: '@mipmap/ic_launcher',
            ),
            iOS: const DarwinNotificationDetails(
              sound: 'notif_sound.wav',
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          payload: payload,
        );
      } catch (fallbackErr) {
        debugPrint('[NotificationService] Fallback showNewJobNotification error: $fallbackErr');
      }
    }
  }

  /// Minta izin notifikasi untuk Android 13+ (POST_NOTIFICATIONS) dan iOS
  static Future<void> _requestPermissions() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Untuk iOS foreground presentation
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// Sinkronisasi FCM Token ke endpoint Backend /api/v1/device-token
  static void _setupTokenSync() {
    FirebaseMessaging.instance.getToken().then((token) {
      if (token != null && token.isNotEmpty) {
        debugPrint('[FCM Token] $token');
        syncDeviceToken(token);
      }
    }).catchError((e) {
      debugPrint('[FCM Token] Notice: $e');
    });

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      debugPrint('[FCM Token Refresh] $newToken');
      syncDeviceToken(newToken);
    });
  }

  /// Simpan FCM Device Token ke Backend Laravel
  static Future<void> syncDeviceToken(String token, {String? userToken}) async {
    try {
      final baseUrl = AppConfig.baseUrl;

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      if (userToken != null && userToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $userToken';
      }

      final platform =
          (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
              ? 'ios'
              : 'android';

      await http.post(
        Uri.parse('$baseUrl/device-token'),
        headers: headers,
        body: jsonEncode({
          'token': token,
          'platform': platform,
        }),
      );
    } catch (_) {
      // Offline fallback silent
    }
  }

  /// Unsubscribe topic saat user logout jika diperlukan
  static Future<void> unsubscribeFromJobTopic() async {
    if (!_isMobilePlatform) return;
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic('lowongan_baru');
    } catch (_) {}
  }

  /// Navigasi langsung ke Detail Lowongan
  static void navigateToJobDetail(String? jobId, {String? title, String? company}) {
    if (jobId == null || jobId.trim().isEmpty) return;
    final id = int.tryParse(jobId) ?? 1;

    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => DetailLowonganPage(
          lowongan: LowonganModel(
            id: id,
            judul: title ?? 'Detail Lowongan',
            tipe: 'Internship',
            durasi: '6 Bulan',
            gaji: 'Rp. 3.000.000 - 4.000.000/',
            periodeGaji: 'Month',
            tags: const ['Figma', 'UIUX', 'Developer'],
            namaPerusahaan: company ?? 'Perusahaan Mitra',
            isVerified: true,
            lokasi: 'Jakarta, Indonesia',
            logoUrl: null,
            logoTag: 'solu',
            waktuPosting: 'Baru saja',
            batasWaktu: 'Batas : 31 Desember 2027',
          ),
        ),
      ),
    );
  }
}

