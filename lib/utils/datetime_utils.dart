class DateTimeUtils {
  /// Ensures any incoming date is in UTC
  static DateTime toUtc(DateTime dt) => dt.toUtc();

  /// Gets current time in UTC
  static DateTime nowUtc() => DateTime.now().toUtc();

  /// Converts a UTC date to local for display
  static String formatLocal(DateTime utcDate, {bool withTime = true}) {
    final local = utcDate.toLocal();
    return withTime
        ? "${local.year}-${_two(local.month)}-${_two(local.day)} ${_two(local.hour)}:${_two(local.minute)}"
        : "${local.year}-${_two(local.month)}-${_two(local.day)}";
  }

  static String _two(int val) => val.toString().padLeft(2, '0');
}
