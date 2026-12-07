/// Centralized animation and timing constants.
abstract final class AppDurations {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration splash = Duration(seconds: 2);
  static const Duration snackbar = Duration(seconds: 3);
  static const Duration pageTransition = Duration(milliseconds: 250);
  static const Duration debounce = Duration(milliseconds: 400);
}
