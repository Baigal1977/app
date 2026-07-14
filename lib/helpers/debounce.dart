import 'dart:async';

/// Drop-in replacement for the discontinued `just_debounce_it` package, which
/// pins `sdk: <3.0.0`. Calls coalesce per [target]: instance tear-offs of the
/// same method on the same object compare equal in Dart, so repeated calls
/// from one widget's listener reset a single timer rather than stacking.
class Debounce {
  static final Map<Function, Timer> _timers = {};

  static void milliseconds(int ms, Function target,
      [List<dynamic> args = const []]) {
    _timers.remove(target)?.cancel();
    _timers[target] = Timer(Duration(milliseconds: ms), () {
      _timers.remove(target);
      Function.apply(target, args);
    });
  }
}
