/// Small date helpers so screens never format dates inline.
abstract final class DateFormatting {
  /// Formats [value] in local time as `dd/MM/yyyy HH:mm`.
  static String dateTime(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }
}
