import 'package:intl/intl.dart';

/// Format tanggal berbahasa Indonesia yang dipakai konsisten di seluruh UI.
class AppDateFormatters {
  AppDateFormatters._();

  static final DateFormat _shortDate = DateFormat('d MMM yyyy', 'id_ID');
  static final DateFormat _longDate = DateFormat('d MMMM yyyy', 'id_ID');
  static final DateFormat _dayDate = DateFormat('EEEE, d MMM yyyy', 'id_ID');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _fullDate = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
  static final DateFormat _dayNumber = DateFormat('d', 'id_ID');
  static final DateFormat _monthShort = DateFormat('MMM', 'id_ID');

  /// Contoh: `24 Des 2026`
  static String shortDate(DateTime date) => _shortDate.format(date);

  /// Contoh: `24 Desember 2026`
  static String longDate(DateTime date) => _longDate.format(date);

  /// Contoh: `Jumat, 11 Des 2026`
  static String dayDate(DateTime date) => _dayDate.format(date);

  /// Contoh: `Desember 2026`
  static String monthYear(DateTime date) =>
      _capitalize(_monthYear.format(date));

  /// Contoh: `KAMIS, 10 DESEMBER 2026`
  static String fullDateUpper(DateTime date) =>
      _fullDate.format(date).toUpperCase();

  /// Contoh: `3 DES 2026`
  static String examDateUpper(DateTime date) => shortDate(date).toUpperCase();

  /// Contoh: `4`
  static String dayNumber(DateTime date) => _dayNumber.format(date);

  /// Contoh: `Sep`
  static String monthShort(DateTime date) => _monthShort.format(date);

  static String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return value[0].toUpperCase() + value.substring(1);
  }
}
