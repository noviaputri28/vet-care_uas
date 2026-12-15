import 'package:flutter_test/flutter_test.dart';
import 'package:vetcare/models/medical_record_model.dart';
import 'package:vetcare/services/clinic_business_logic.dart';

MedicalRecordModel _record({
  int? id,
  DateTime? examDate,
  String vaccineType = MedicalRecordModel.vaccineNone,
  DateTime? vaccineDate,
}) {
  final DateTime exam = examDate ?? DateTime(2026, 1, 1);
  return MedicalRecordModel(
    id: id,
    petId: 1,
    examDate: exam,
    vaccineType: vaccineType,
    vaccineDate: vaccineDate,
  );
}

void main() {
  group('Slot waktu', () {
    test('menghasilkan 18 slot dari 09.00 sampai 14.40', () {
      final List<String> slots = ClinicBusinessLogic.generateTimeSlots();

      expect(slots.length, 18);
      expect(slots.first, '09:00');
      expect(slots.last, '14:40');
      expect(slots.contains('15:00'), isFalse);
      expect(
        ClinicBusinessLogic.parseSlotToMinutes(slots[1]) -
            ClinicBusinessLogic.parseSlotToMinutes(slots[0]),
        20,
      );
    });

    test('menampilkan rentang slot 20 menit', () {
      expect(ClinicBusinessLogic.slotRangeLabel('10:00'), '10:00–10:20');
      expect(ClinicBusinessLogic.slotRangeLabel('14:40'), '14:40–15:00');
    });

    test('slot terisi tidak tersedia, slot lain tersedia', () {
      final Set<String> booked = <String>{'10:00', '13:40'};

      expect(
        ClinicBusinessLogic.isSlotAvailable(slot: '10:00', bookedSlots: booked),
        isFalse,
      );
      expect(
        ClinicBusinessLogic.isSlotAvailable(slot: '10:20', bookedSlots: booked),
        isTrue,
      );
    });
  });

  group('Jadwal vaksin berikutnya', () {
    test('dosis 1 berlanjut ke dosis 2 setelah 21 hari', () {
      final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
        lastVaccineType: MedicalRecordModel.vaccineDose1,
        lastDate: DateTime(2026, 1, 1),
      );

      expect(next, isNotNull);
      expect(next!.vaccineType, MedicalRecordModel.vaccineDose2);
      expect(next.date, DateTime(2026, 1, 22));
      expect(next.label, 'Vaksin Dasar Dosis 2');
    });

    test('dosis 2 berlanjut ke dosis 3 setelah 21 hari', () {
      final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
        lastVaccineType: MedicalRecordModel.vaccineDose2,
        lastDate: DateTime(2026, 2, 1),
      );

      expect(next, isNotNull);
      expect(next!.vaccineType, MedicalRecordModel.vaccineDose3);
      expect(next.date, DateTime(2026, 2, 22));
    });

    test('dosis 3 berlanjut ke booster setelah 365 hari', () {
      final DateTime base = DateTime(2024, 2, 29);
      final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
        lastVaccineType: MedicalRecordModel.vaccineDose3,
        lastDate: base,
      );

      expect(next, isNotNull);
      expect(next!.vaccineType, MedicalRecordModel.vaccineBooster);
      expect(next.date.difference(base).inDays, 365);
      expect(next.label, 'Booster Tahunan');
    });

    test('booster berulang setiap 365 hari', () {
      final DateTime base = DateTime(2025, 12, 15);
      final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
        lastVaccineType: MedicalRecordModel.vaccineBooster,
        lastDate: base,
      );

      expect(next, isNotNull);
      expect(next!.vaccineType, MedicalRecordModel.vaccineBooster);
      expect(next.date, DateTime(2026, 12, 15));
    });

    test('tanpa vaksin tidak memiliki jadwal berikutnya', () {
      final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
        lastVaccineType: MedicalRecordModel.vaccineNone,
        lastDate: DateTime(2026, 1, 1),
      );

      expect(next, isNull);
    });
  });

  group('Riwayat vaksin', () {
    test('memilih vaksin dengan tanggal pemberian terbaru', () {
      final List<MedicalRecordModel> records = <MedicalRecordModel>[
        _record(
          id: 1,
          examDate: DateTime(2026, 5, 1),
          vaccineType: MedicalRecordModel.vaccineDose1,
          vaccineDate: DateTime(2026, 4, 1),
        ),
        _record(
          id: 2,
          examDate: DateTime(2026, 1, 1),
          vaccineType: MedicalRecordModel.vaccineDose2,
          vaccineDate: DateTime(2026, 6, 10),
        ),
        _record(
          id: 3,
          examDate: DateTime(2026, 7, 1),
          vaccineType: MedicalRecordModel.vaccineNone,
        ),
      ];

      final MedicalRecordModel? latest =
          ClinicBusinessLogic.latestVaccineRecord(records);
      expect(latest?.id, 2);

      final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineFromRecords(
        records,
      );
      expect(next, isNotNull);
      expect(next!.vaccineType, MedicalRecordModel.vaccineDose3);
      expect(next.date, DateTime(2026, 7, 1));
    });

    test('tanggal vaksin sama memilih catatan dengan id lebih tinggi', () {
      final DateTime sameDate = DateTime(2026, 3, 3);
      final List<MedicalRecordModel> records = <MedicalRecordModel>[
        _record(
          id: 4,
          vaccineType: MedicalRecordModel.vaccineDose1,
          vaccineDate: sameDate,
        ),
        _record(
          id: 9,
          vaccineType: MedicalRecordModel.vaccineDose2,
          vaccineDate: sameDate,
        ),
      ];

      expect(ClinicBusinessLogic.latestVaccineRecord(records)?.id, 9);
    });

    test('riwayat tanpa vaksin menghasilkan jadwal kosong', () {
      final List<MedicalRecordModel> records = <MedicalRecordModel>[
        _record(id: 1),
        _record(id: 2),
      ];

      expect(ClinicBusinessLogic.nextVaccineFromRecords(records), isNull);
    });
  });

  group('Usia hewan', () {
    test('menghitung tahun, bulan, dan hari dengan benar', () {
      final AgeInfo age = ClinicBusinessLogic.ageFromBirthDate(
        DateTime(2024, 9, 4),
        now: DateTime(2026, 12, 15),
      );

      expect(age.years, 2);
      expect(age.months, 3);
      expect(age.days, 11);
      expect(age.label, '2 tahun 3 bulan');
    });

    test('meminjam hari dari bulan sebelumnya saat belum berulang tahun', () {
      final AgeInfo age = ClinicBusinessLogic.ageFromBirthDate(
        DateTime(2024, 12, 20),
        now: DateTime(2025, 12, 15),
      );

      expect(age.years, 0);
      expect(age.months, 11);
      expect(age.days, 25);
      expect(age.label, '11 bulan');
    });

    test('bayi baru lahir ditampilkan dalam hari', () {
      final AgeInfo age = ClinicBusinessLogic.ageFromBirthDate(
        DateTime(2026, 12, 1),
        now: DateTime(2026, 12, 15),
      );

      expect(age.label, '14 hari');
    });
  });

  group('Pengingat vaksin', () {
    test('batas segera tujuh hari dan status terlambat', () {
      final DateTime today = DateTime(2026, 12, 15);

      expect(
        ClinicBusinessLogic.daysUntil(DateTime(2026, 12, 22), from: today),
        7,
      );
      expect(
        ClinicBusinessLogic.isDueSoon(DateTime(2026, 12, 22), today: today),
        isTrue,
      );
      expect(
        ClinicBusinessLogic.isDueSoon(DateTime(2026, 12, 23), today: today),
        isFalse,
      );
      expect(
        ClinicBusinessLogic.isOverdue(DateTime(2026, 12, 14), today: today),
        isTrue,
      );
      expect(
        ClinicBusinessLogic.isOverdue(DateTime(2026, 12, 15), today: today),
        isFalse,
      );
    });

    test('label jenis vaksin konsisten', () {
      expect(
        ClinicBusinessLogic.vaccineTypeLabel(MedicalRecordModel.vaccineDose1),
        'Vaksin Dasar Dosis 1',
      );
      expect(
        ClinicBusinessLogic.vaccineTypeLabel(MedicalRecordModel.vaccineBooster),
        'Booster Tahunan',
      );
      expect(
        ClinicBusinessLogic.vaccineTypeLabel(MedicalRecordModel.vaccineNone),
        'Tidak Ada Vaksin',
      );
    });
  });

  group('Contoh uji wajib PRD', () {
    test(
      'Test 2: dosis 1 pada 1 Februari 2027 menghasilkan 22 Februari 2027',
      () {
        final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
          lastVaccineType: MedicalRecordModel.vaccineDose1,
          lastDate: DateTime(2027, 2, 1),
        );

        expect(next?.vaccineType, MedicalRecordModel.vaccineDose2);
        expect(next?.date, DateTime(2027, 2, 22));
      },
    );

    test(
      'Test 3: dosis 2 pada 22 Februari 2027 menghasilkan 15 Maret 2027',
      () {
        final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
          lastVaccineType: MedicalRecordModel.vaccineDose2,
          lastDate: DateTime(2027, 2, 22),
        );

        expect(next?.vaccineType, MedicalRecordModel.vaccineDose3);
        expect(next?.date, DateTime(2027, 3, 15));
      },
    );

    test('Test 4: dosis 3 pada 15 Maret 2027 menghasilkan 14 Maret 2028', () {
      final NextVaccineInfo? next = ClinicBusinessLogic.nextVaccineAfter(
        lastVaccineType: MedicalRecordModel.vaccineDose3,
        lastDate: DateTime(2027, 3, 15),
      );

      expect(next?.vaccineType, MedicalRecordModel.vaccineBooster);
      expect(next?.date, DateTime(2028, 3, 14));
    });

    test('Test 5: slot 09:20 pada 10 Mei 2027 yang dipesan tidak tersedia', () {
      final Set<String> booked = <String>{'09:20'};

      expect(
        ClinicBusinessLogic.isSlotAvailable(slot: '09:20', bookedSlots: booked),
        isFalse,
      );
      expect(
        ClinicBusinessLogic.isSlotAvailable(slot: '09:40', bookedSlots: booked),
        isTrue,
      );
    });
  });
}
