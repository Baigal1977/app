import 'package:karaoke/app.dart';
import 'package:karaoke/runner.dart';

void main() async {
  MyApp.debug = false;
  await runSentry();
}
