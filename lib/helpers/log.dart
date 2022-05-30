import 'package:gerkaraoke/helpers/services.dart';
import 'package:logger/logger.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Logger logger() => service<Logger>();

void info(dynamic val) {
  assert(() {
    final file = StackTrace.current.toString().split('\n')[2];
    final prefix = file.split('(').last.split(')').first;

    print('($prefix) $val');
    return true;
  }());
}

void trackError(dynamic err) {
  try {
    logger().e(err);
  } catch (ex) {
    info(ex);
  }

  try {
    Sentry.captureException(err, stackTrace: StackTrace.current);
  } catch (ex) {
    info(ex);
  }
}
