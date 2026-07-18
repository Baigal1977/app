import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/helpers/push.dart';
import 'package:gerkaraoke/runner.dart';

void main() async {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });

  WidgetsFlutterBinding.ensureInitialized();

  MyApp.debug = false;

  await initKaraoke();
  await MyApp.init();

  // Non-blocking + self-guarding: if Firebase config isn't in place yet the app
  // still starts normally and push stays off.
  PushNotifications.init();

  runApp(const MyApp());
}
