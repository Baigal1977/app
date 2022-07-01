import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/runner.dart';
import 'package:get_it/get_it.dart';

void main() async {
  MyApp.debug = false;

  await initKaraoke();
  await runSentry();
}
