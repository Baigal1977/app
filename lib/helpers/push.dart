import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/pages/notifications.dart';
import 'package:gerkaraoke/services/api.dart';

/// Background / terminated FCM handler. Must be a top-level, vm:entry-point
/// function. Notification-type messages are drawn by the OS tray itself; we only
/// need Firebase initialized in the background isolate so it doesn't crash.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// FCM push + in-app notification plumbing.
///
/// Deliberately NON-FATAL: [init] swallows a missing/half-configured Firebase
/// setup so the app keeps working before the new project's `google-services.json`
/// / `GoogleService-Info.plist` are in place — push just stays off until then.
///
/// The backend has no per-user read state, so unread is tracked locally: the
/// highest notification id the user has opened is stored in prefs and compared
/// against the server list.
class PushNotifications {
  PushNotifications._();

  static const _lastSeenKey = 'notif_last_seen_id';
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'ayaduu_push',
    'Мэдэгдэл',
    description: 'AyaDuu-н мэдэгдэл',
    importance: Importance.high,
  );

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  /// Live unread count for badges. Updated on fetch and on foreground messages.
  static final ValueNotifier<int> unread = ValueNotifier<int>(0);

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      info('Firebase not configured — push disabled: $e');
      return;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    await _initLocal();

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    // iOS: also show the alert while the app is foregrounded.
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Register for token updates FIRST — on iOS the token only becomes
    // available after APNs registration, delivered here.
    messaging.onTokenRefresh.listen(_register);
    try {
      final token = await messaging.getToken();
      if (token != null) await _register(token);
    } catch (e) {
      // iOS before APNs is ready throws `apns-token-not-set` (always on the
      // simulator). onTokenRefresh delivers it once APNs registers on a device.
      info('FCM token deferred: $e');
    }

    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n != null) _show(n.title, n.body);
      unread.value = unread.value + 1;
    });

    // Tapping a system-tray push while backgrounded → open the inbox.
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _openInbox());
    // Cold start from a push tap.
    final initial = await messaging.getInitialMessage();
    if (initial != null) _openInbox();

    // Prime the badge from the server on launch.
    refreshUnread();
  }

  /// Open the in-app inbox via the root navigator (used from notification taps).
  static void _openInbox() {
    final nav = MyApp.navigatorKey.currentState;
    if (nav == null) return;
    nav.push(MaterialPageRoute(builder: (_) => const NotificationsPage()));
  }

  static Future<void> _initLocal() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _local.initialize(
      settings,
      onDidReceiveNotificationResponse: (_) => _openInbox(),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  static void _show(String? title, String? body) {
    _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  static Future<void> _register(String token) async {
    final platform =
        Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'unknown');
    await service<ApiService>().registerDeviceToken(token, platform);
  }

  /// Recompute the unread count from the server list.
  static Future<int> refreshUnread() async {
    final list = await service<ApiService>().notifications(limit: 50);
    final prefs = await SharedPreferences.getInstance();
    final lastSeen = prefs.getInt(_lastSeenKey) ?? 0;
    final count = list.where((n) => n.id > lastSeen).length;
    unread.value = count;
    return count;
  }

  /// Mark everything up to [maxId] as seen (called when the inbox opens).
  static Future<void> markSeen(int maxId) async {
    final prefs = await SharedPreferences.getInstance();
    final lastSeen = prefs.getInt(_lastSeenKey) ?? 0;
    if (maxId > lastSeen) await prefs.setInt(_lastSeenKey, maxId);
    unread.value = 0;
  }
}
