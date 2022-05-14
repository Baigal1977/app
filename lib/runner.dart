import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:karaoke/app.dart';
import 'package:karaoke/firebase_options.dart';
import 'package:karaoke/helpers/log.dart';
import 'package:karaoke/models/class/audio.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  await Firebase.initializeApp();
  info('from background');
  info(message);
}

Future<void> runner() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  try {
    await MyApp.init();
  } catch (e) {
    trackError(e);
  }

  runZonedGuarded<Future<void>>(() async {
    runApp(const MyApp());
  }, (err, stack) {
    trackError({'err': err, 'stack': stack});
  });
}

Future<void> runSentry() async {
  await SentryFlutter.init(
    (options) {
      options.dsn = 'https://8bb1596f583c4e9a8b4d2f0bbbbb94b8@o1158099.ingest.sentry.io/6240940';
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
      // We recommend adjusting this value in production.
      options.tracesSampleRate = 1.0;
    },
    appRunner: () => runner(),
  );
}

Future<void> configure() async {
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
}

Future<AudioHandler> initKaraoke() async {
  return await AudioService.init(
    builder: () => KaraokeAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.dralien.karaoke.channel.audio',
      androidNotificationChannelName: 'Karaoke',
    ),
  );
}
