/// Helper tanggal tanpa komponen jam.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Format ISO `yyyy-MM-dd` untuk penyimpanan SQLite.
String isoDate(DateTime value) {
  final date = dateOnly(value);
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
