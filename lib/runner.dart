import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/firebase_options.dart';
import 'package:gerkaraoke/helpers/audio.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:get_it/get_it.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    trackError(e);
  }

  info('from background');
  info(message);
}

Future<void> runner() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    trackError(e);
  }

  try {
    await MyApp.init();
  } catch (e) {
    trackError(e);
  }

  runZonedGuarded<Future<void>>(() async {
    runApp(DevicePreview(
      enabled: MyApp.debug,
      builder: (context) => const MyApp(),
    ));
  }, (err, stack) {
    trackError({'err': err, 'stack': stack});
  });
}

Future<void> runSentry() async {
  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://8bb1596f583c4e9a8b4d2f0bbbbb94b8@o1158099.ingest.sentry.io/6240940';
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

Future<AudioPlayerHandler> initKaraoke() async {
  final handler = await AudioService.init(
    builder: () => AudioPlayerHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.dralien.karaoke.channel.audio',
      androidNotificationChannelName: 'Karaoke',
    ),
  );

  GetIt.instance.registerSingleton(handler);

  return handler;
}
