import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vetcare/models/appointment_model.dart';
import 'package:vetcare/models/medical_record_model.dart';
import 'package:vetcare/models/pet_model.dart';
import 'package:vetcare/providers/appointment_provider.dart';
import 'package:vetcare/providers/pet_provider.dart';
import 'package:vetcare/router/app_router.dart';
import 'package:vetcare/services/clinic_business_logic.dart';
import 'package:vetcare/theme/app_theme.dart';
import 'package:vetcare/utils/date_only.dart';

/// Provider demo berisi data contoh agar layar dapat dirender tanpa SQLite.
class _DemoPetProvider extends PetProvider {
  _DemoPetProvider()
    : _pets = <PetModel>[
        PetModel(
          id: 1,
          ownerName: 'Nadia Putri',
          ownerPhone: '081234567810',
          ownerAddress: 'Jl. Melati No. 18, Bandung',
          petName: 'Milo',
          petType: 'Kucing',
          birthDate: DateTime(2024, 9, 4),
        ),
        PetModel(
          id: 2,
          ownerName: 'Raka Pratama',
          ownerPhone: '081324567822',
          ownerAddress: 'Jl. Kenanga No. 7, Bandung',
          petName: 'Luna',
          petType: 'Anjing',
          birthDate: DateTime(2022, 5, 10),
        ),
        PetModel(
          id: 3,
          ownerName: 'Dina Rahma',
          ownerPhone: '085735678400',
          ownerAddress: 'Jl. Anggrek No. 22, Cimahi',
          petName: 'Babu',
          petType: 'Kelinci',
          birthDate: DateTime(2025, 1, 20),
        ),
        PetModel(
          id: 4,
          ownerName: 'Sari Wulandari',
          ownerPhone: '081298765432',
          ownerAddress: 'Jl. Mawar No. 3, Bandung',
          petName: 'Ciko',
          petType: 'Anjing',
          birthDate: DateTime(2023, 3, 15),
        ),
        PetModel(
          id: 5,
          ownerName: 'Bima Saputra',
          ownerPhone: '082145678901',
          ownerAddress: 'Jl. Dahlia No. 9, Bandung',
          petName: 'Kiko',
          petType: 'Kucing',
          birthDate: DateTime(2024, 11, 2),
        ),
        PetModel(
          id: 6,
          ownerName: 'Ayu Lestari',
          ownerPhone: '085712345678',
          ownerAddress: 'Jl. Flamboyan No. 5, Bandung',
          petName: 'Piko',
          petType: 'Burung',
          birthDate: DateTime(2025, 6, 12),
        ),
      ],
      _records = <MedicalRecordModel>[
        MedicalRecordModel(
          id: 1,
          petId: 1,
          examDate: dateOnly(DateTime.now()).subtract(const Duration(days: 14)),
          complaint: 'Nafsu makan menurun',
          diagnosis: 'Kondisi umum baik',
          notes: 'Pantau nafsu makan dan aktivitas.',
          vaccineType: MedicalRecordModel.vaccineDose1,
          vaccineDate: dateOnly(DateTime.now())
              .subtract(const Duration(days: 14)),
        ),
        MedicalRecordModel(
          id: 2,
          petId: 2,
          examDate: dateOnly(DateTime.now())
              .subtract(const Duration(days: 300)),
          complaint: 'Kontrol tahunan',
          diagnosis: 'Sehat',
          notes: 'Lanjutkan vaksinasi tahunan.',
          vaccineType: MedicalRecordModel.vaccineDose3,
          vaccineDate: dateOnly(DateTime.now())
              .subtract(const Duration(days: 300)),
        ),
        MedicalRecordModel(
          id: 3,
          petId: 4,
          examDate: dateOnly(DateTime.now()).subtract(const Duration(days: 5)),
          complaint: 'Pemeriksaan rutin',
          diagnosis: 'Sehat',
          notes: 'Tidak ada tindakan lanjutan.',
          vaccineType: MedicalRecordModel.vaccineDose2,
          vaccineDate: dateOnly(DateTime.now())
              .subtract(const Duration(days: 5)),
        ),
        MedicalRecordModel(
          id: 4,
          petId: 6,
          examDate: dateOnly(DateTime.now())
              .subtract(const Duration(days: 358)),
          complaint: 'Vaksinasi rutin',
          diagnosis: 'Sehat',
          notes: 'Booster tahunan berikutnya dijadwalkan otomatis.',
          vaccineType: MedicalRecordModel.vaccineDose3,
          vaccineDate: dateOnly(DateTime.now())
              .subtract(const Duration(days: 358)),
        ),
      ];

  final List<PetModel> _pets;
  final List<MedicalRecordModel> _records;
  String _searchQuery = '';
  String _typeFilter = 'Semua';

  @override
  List<PetModel> get pets => List<PetModel>.unmodifiable(_pets);

  @override
  bool get isLoading => false;

  @override
  String? get error => null;

  @override
  String get searchQuery => _searchQuery;

  @override
  String get typeFilter => _typeFilter;

  @override
  bool get hasData => _pets.isNotEmpty;

  @override
  List<PetModel> get filteredPets {
    final String query = _searchQuery.trim().toLowerCase();
    return _pets.where((PetModel pet) {
      final bool matchesQuery =
          query.isEmpty ||
          pet.petName.toLowerCase().contains(query) ||
          pet.ownerName.toLowerCase().contains(query);
      final bool matchesType =
          _typeFilter == 'Semua' || pet.petType == _typeFilter;
      return matchesQuery && matchesType;
    }).toList();
  }

  @override
  List<PetModel> get petsWithUpcomingVaccine =>
      _pets.where((PetModel pet) => nextVaccineForPet(pet) != null).toList();

  @override
  List<VaccineReminder> get vaccineReminders {
    final List<VaccineReminder> reminders =
        <VaccineReminder>[
          for (final PetModel pet in _pets)
            if (nextVaccineForPet(pet) != null)
              VaccineReminder(pet: pet, next: nextVaccineForPet(pet)!),
        ]..sort(
          (VaccineReminder a, VaccineReminder b) =>
              a.next.date.compareTo(b.next.date),
        );
    return reminders;
  }

  @override
  int get soonVaccineCount => vaccineReminders
      .where((VaccineReminder reminder) => reminder.isDueSoon)
      .length;

  @override
  Future<void> loadData({bool showLoading = true}) async {}

  @override
  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  @override
  void setTypeFilter(String value) {
    _typeFilter = value;
    notifyListeners();
  }

  @override
  PetModel? petById(int id) {
    for (final PetModel pet in _pets) {
      if (pet.id == id) {
        return pet;
      }
    }
    return null;
  }

  @override
  List<MedicalRecordModel> recordsForPet(int petId) {
    return _records
        .where((MedicalRecordModel record) => record.petId == petId)
        .toList()
      ..sort((MedicalRecordModel a, MedicalRecordModel b) {
        final int byDate = b.examDate.compareTo(a.examDate);
        if (byDate != 0) {
          return byDate;
        }
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
  }

  @override
  MedicalRecordModel? latestVaccineForPet(int petId) =>
      ClinicBusinessLogic.latestVaccineRecord(recordsForPet(petId));

  @override
  NextVaccineInfo? nextVaccineForPet(PetModel pet) {
    if (pet.id == null) {
      return null;
    }
    return ClinicBusinessLogic.nextVaccineFromRecords(recordsForPet(pet.id!));
  }

  @override
  NextVaccineInfo? nextVaccineForPetId(int petId) =>
      ClinicBusinessLogic.nextVaccineFromRecords(recordsForPet(petId));
}

class _DemoAppointmentProvider extends AppointmentProvider {
  _DemoAppointmentProvider();

  final DateTime _today = dateOnly(DateTime.now());

  @override
  List<AppointmentModel> get todayAppointments => <AppointmentModel>[
    AppointmentModel(
      id: 1,
      petId: 1,
      date: _today,
      slotTime: '09:00',
      visitType: AppointmentModel.visitTypeCheckup,
      complaint: 'Pemeriksaan rutin',
      status: AppointmentModel.statusScheduled,
      petName: 'Milo',
      petType: 'Kucing',
      ownerName: 'Nadia Putri',
    ),
    AppointmentModel(
      id: 2,
      petId: 2,
      date: _today,
      slotTime: '10:20',
      visitType: AppointmentModel.visitTypeVaccination,
      complaint: 'Vaksinasi tahunan',
      status: AppointmentModel.statusDone,
      petName: 'Luna',
      petType: 'Anjing',
      ownerName: 'Raka Pratama',
    ),
    AppointmentModel(
      id: 3,
      petId: 3,
      date: _today,
      slotTime: '13:40',
      visitType: AppointmentModel.visitTypeCheckup,
      complaint: 'Nafsu makan menurun',
      status: AppointmentModel.statusScheduled,
      petName: 'Babu',
      petType: 'Kelinci',
      ownerName: 'Dina Rahma',
    ),
  ];

  @override
  bool get isLoading => false;

  @override
  String? get error => null;

  @override
  DateTime get today => _today;

  @override
  int get bookedCountToday => 3;

  @override
  int get totalSlots => ClinicBusinessLogic.generateTimeSlots().length;

  @override
  int get availableSlotsToday => totalSlots - bookedCountToday;

  @override
  Future<void> loadTodayAppointments() async {}

  @override
  Future<AppointmentModel?> getAppointmentById(int id) async => null;

  @override
  Future<Set<String>> fetchBookedSlots(
    DateTime date, {
    int? excludeAppointmentId,
  }) async {
    if (dateOnly(date) == _today) {
      return <String>{'09:00', '10:20', '13:40'};
    }
    return <String>{};
  }
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String fileName,
) async {
  await tester.pumpAndSettle();
  final RenderRepaintBoundary boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ui.Image image = (await tester.runAsync(
    () => boundary.toImage(pixelRatio: 2),
  ))!;
  final ByteData? data = await tester.runAsync<ByteData?>(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  final Directory directory = Directory('screenshots')
    ..createSync(recursive: true);
  File('${directory.path}/$fileName.png')
      .writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    final FontLoader interLoader = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
    await interLoader.load();
    final FontLoader iconLoader = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await iconLoader.load();
  });

  testWidgets('menghasilkan screenshot seluruh layar utama', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final GlobalKey boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MultiProvider(
        providers: <ChangeNotifierProvider<ChangeNotifier>>[
          ChangeNotifierProvider<PetProvider>.value(value: _DemoPetProvider()),
          ChangeNotifierProvider<AppointmentProvider>.value(
            value: _DemoAppointmentProvider(),
          ),
        ],
        child: RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp.router(
            title: 'VetCare',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: appRouter,
            locale: const Locale('id', 'ID'),
            supportedLocales: const <Locale>[
              Locale('id', 'ID'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
          ),
        ),
      ),
    );

    await _capture(tester, boundaryKey, '01-beranda');

    appRouter.go('/pets');
    await _capture(tester, boundaryKey, '02-data-pasien');

    appRouter.go('/pets/1');
    await _capture(tester, boundaryKey, '03-detail-hewan');

    appRouter.go('/booking');
    await _capture(tester, boundaryKey, '04-booking-janji-temu');

    appRouter.go('/pets/form');
    await _capture(tester, boundaryKey, '05-form-pasien');

    appRouter.go('/pets/1/records/new');
    await _capture(tester, boundaryKey, '06-catatan-pemeriksaan');
  });
}
