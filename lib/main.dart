import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/runner.dart';

void main() async {
  MyApp.debug = false;
  await runSentry();
}
