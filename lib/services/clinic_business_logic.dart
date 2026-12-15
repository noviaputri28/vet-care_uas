import '../models/medical_record_model.dart';
import '../utils/date_only.dart';

/// Dilempar ketika slot yang dipilih sudah dipesan janji temu lain.
class SlotAlreadyBookedException implements Exception {
  SlotAlreadyBookedException(this.slot);

  final String slot;

  @override
  String toString() => 'Slot $slot sudah dipesan.';
}

/// Hasil perhitungan usia hewan.
class AgeInfo {
  const AgeInfo({
    required this.years,
    required this.months,
    required this.days,
  });

  final int years;
  final int months;
  final int days;

  String get label {
    if (years > 0) {
      return months > 0 ? '$years tahun $months bulan' : '$years tahun';
    }
    if (months > 0) {
      return '$months bulan';
    }
    return '$days hari';
  }
}

/// Jadwal vaksin berikutnya yang dihitung dari tanggal pemberian aktual.
class NextVaccineInfo {
  const NextVaccineInfo({
    required this.vaccineType,
    required this.date,
    required this.previousVaccineType,
    required this.previousDate,
  });

  final String vaccineType;
  final DateTime date;
  final String previousVaccineType;
  final DateTime previousDate;

  String get label => ClinicBusinessLogic.vaccineTypeLabel(vaccineType);
  String get previousLabel =>
      ClinicBusinessLogic.vaccineTypeLabel(previousVaccineType);
}

/// Seluruh aturan bisnis klinik yang murni (tanpa widget & tanpa database).
///
/// Angka-angka aturan sengaja dibuat sebagai konstanta agar mudah diubah
/// secara langsung saat sesi demo bersama dosen.
class ClinicBusinessLogic {
  ClinicBusinessLogic._();

  static const int jamBuka = 9;
  static const int jamTutup = 15;
  static const int durasiSlotMenit = 20;

  static const int intervalDosisDasarHari = 21;
  static const int intervalBoosterHari = 365;

  /// Ambang "Segera" untuk pengingat vaksin (dalam hari).
  static const int batasSegeraHari = 7;

  static const String jamOperasionalLabel = '09.00–15.00 · 20 menit per slot';

  static const List<String> vaccineOptionCodes = <String>[
    MedicalRecordModel.vaccineNone,
    MedicalRecordModel.vaccineDose1,
    MedicalRecordModel.vaccineDose2,
    MedicalRecordModel.vaccineDose3,
    MedicalRecordModel.vaccineBooster,
  ];

  /// Menghasilkan 18 slot dari pukul 09.00 sampai 14.40.
  static List<String> generateTimeSlots({
    int openHour = jamBuka,
    int closeHour = jamTutup,
    int slotMinutes = durasiSlotMenit,
  }) {
    final List<String> slots = <String>[];
    final int endMinutes = closeHour * 60;
    int currentMinutes = openHour * 60;
    while (currentMinutes < endMinutes) {
      slots.add(_formatHourMinute(currentMinutes));
      currentMinutes += slotMinutes;
    }
    return slots;
  }

  /// Contoh: `10:00` menjadi `10:00–10:20`.
  static String slotRangeLabel(String slot) {
    final int minutes = parseSlotToMinutes(slot);
    return '$slot–${_formatHourMinute(minutes + durasiSlotMenit)}';
  }

  static int parseSlotToMinutes(String slot) {
    final List<String> parts = slot.split(':');
    if (parts.length != 2) {
      return 0;
    }
    final int hour = int.tryParse(parts[0]) ?? 0;
    final int minute = int.tryParse(parts[1]) ?? 0;
    return hour * 60 + minute;
  }

  static String _formatHourMinute(int totalMinutes) {
    final int hour = (totalMinutes ~/ 60) % 24;
    final int minute = totalMinutes % 60;
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  static bool isSlotAvailable({
    required String slot,
    required Set<String> bookedSlots,
  }) {
    return !bookedSlots.contains(slot);
  }

  /// Menghitung dosis berikutnya dari vaksin terakhir yang benar-benar
  /// diberikan (tanggal aktual).
  static NextVaccineInfo? nextVaccineAfter({
    required String lastVaccineType,
    required DateTime lastDate,
  }) {
    final DateTime base = dateOnly(lastDate);
    switch (lastVaccineType) {
      case MedicalRecordModel.vaccineDose1:
        return NextVaccineInfo(
          vaccineType: MedicalRecordModel.vaccineDose2,
          date: base.add(const Duration(days: intervalDosisDasarHari)),
          previousVaccineType: lastVaccineType,
          previousDate: base,
        );
      case MedicalRecordModel.vaccineDose2:
        return NextVaccineInfo(
          vaccineType: MedicalRecordModel.vaccineDose3,
          date: base.add(const Duration(days: intervalDosisDasarHari)),
          previousVaccineType: lastVaccineType,
          previousDate: base,
        );
      case MedicalRecordModel.vaccineDose3:
        return NextVaccineInfo(
          vaccineType: MedicalRecordModel.vaccineBooster,
          date: base.add(const Duration(days: intervalBoosterHari)),
          previousVaccineType: lastVaccineType,
          previousDate: base,
        );
      case MedicalRecordModel.vaccineBooster:
        return NextVaccineInfo(
          vaccineType: MedicalRecordModel.vaccineBooster,
          date: base.add(const Duration(days: intervalBoosterHari)),
          previousVaccineType: lastVaccineType,
          previousDate: base,
        );
      default:
        return null;
    }
  }

  /// Vaksin terakhir berdasarkan tanggal pemberian aktual (fallback tanggal
  /// pemeriksaan bila tanggal vaksin kosong).
  static MedicalRecordModel? latestVaccineRecord(
    Iterable<MedicalRecordModel> records,
  ) {
    MedicalRecordModel? latest;
    for (final MedicalRecordModel record in records) {
      if (!record.hasVaccine) {
        continue;
      }
      if (latest == null) {
        latest = record;
        continue;
      }
      final DateTime currentDate = dateOnly(record.vaccineDate!);
      final DateTime latestDate = dateOnly(latest.vaccineDate!);
      if (currentDate.isAfter(latestDate) ||
          (currentDate.isAtSameMomentAs(latestDate) &&
              (record.id ?? 0) > (latest.id ?? 0))) {
        latest = record;
      }
    }
    return latest;
  }

  /// Menghitung jadwal vaksin berikutnya dari seluruh riwayat milik hewan.
  static NextVaccineInfo? nextVaccineFromRecords(
    Iterable<MedicalRecordModel> records,
  ) {
    final MedicalRecordModel? latest = latestVaccineRecord(records);
    if (latest == null || latest.vaccineDate == null) {
      return null;
    }
    return nextVaccineAfter(
      lastVaccineType: latest.vaccineType,
      lastDate: latest.vaccineDate!,
    );
  }

  static String vaccineTypeLabel(String code) {
    switch (code) {
      case MedicalRecordModel.vaccineDose1:
        return 'Vaksin Dasar Dosis 1';
      case MedicalRecordModel.vaccineDose2:
        return 'Vaksin Dasar Dosis 2';
      case MedicalRecordModel.vaccineDose3:
        return 'Vaksin Dasar Dosis 3';
      case MedicalRecordModel.vaccineBooster:
        return 'Booster Tahunan';
      case MedicalRecordModel.vaccineNone:
      default:
        return 'Tidak Ada Vaksin';
    }
  }

  static AgeInfo ageFromBirthDate(DateTime birthDate, {DateTime? now}) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    final DateTime birth = dateOnly(birthDate);

    int years = today.year - birth.year;
    int months = today.month - birth.month;
    int days = today.day - birth.day;

    if (days < 0) {
      months -= 1;
      final int daysInPreviousMonth = DateTime(today.year, today.month, 0).day;
      days += daysInPreviousMonth;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    if (years < 0 || months < 0) {
      return const AgeInfo(years: 0, months: 0, days: 0);
    }
    return AgeInfo(years: years, months: months, days: days);
  }

  static int daysUntil(DateTime target, {DateTime? from}) {
    final DateTime start = dateOnly(from ?? DateTime.now());
    final DateTime end = dateOnly(target);
    return end.difference(start).inDays;
  }

  static bool isDueSoon(DateTime target, {DateTime? today}) {
    return daysUntil(target, from: today) <= batasSegeraHari;
  }

  static bool isOverdue(DateTime target, {DateTime? today}) {
    return daysUntil(target, from: today) < 0;
  }
}
