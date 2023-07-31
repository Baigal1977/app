import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/runner.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  MyApp.debug = false;

  await initKaraoke();
  await MyApp.init();

  runApp(const MyApp());
}
