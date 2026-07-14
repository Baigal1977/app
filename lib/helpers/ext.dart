/// Replacements for the handful of `supercharged` extensions this app used.
/// That package is discontinued and pins `sdk: <3.0.0`, so it cannot come
/// along to Dart 3. Only these three duration getters and `filter` were ever
/// called — everything else supercharged offered was unused.
extension DurationInt on int {
  Duration get milliseconds => Duration(milliseconds: this);
  Duration get seconds => Duration(seconds: this);
  Duration get minutes => Duration(minutes: this);
}

extension IterableFilter<T> on Iterable<T> {
  Iterable<T> filter(bool Function(T element) test) => where(test);
}
