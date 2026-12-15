import 'package:flutter/foundation.dart';

import '../models/medical_record_model.dart';
import '../models/pet_model.dart';
import '../services/clinic_business_logic.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';

/// Ringkasan pengingat vaksin untuk satu hewan.
class VaccineReminder {
  const VaccineReminder({required this.pet, required this.next});

  final PetModel pet;
  final NextVaccineInfo next;

  bool get isDueSoon => ClinicBusinessLogic.isDueSoon(next.date);
  bool get isOverdue => ClinicBusinessLogic.isOverdue(next.date);
  int get daysLeft => ClinicBusinessLogic.daysUntil(next.date);
}

/// State management data pemilik, hewan, dan rekam medis.
class PetProvider extends ChangeNotifier {
  PetProvider({DatabaseHelper? database})
    : _db = database ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  List<PetModel> _pets = <PetModel>[];
  List<MedicalRecordModel> _records = <MedicalRecordModel>[];
  final Map<int, List<MedicalRecordModel>> _recordsByPet =
      <int, List<MedicalRecordModel>>{};
  final Map<int, NextVaccineInfo?> _nextVaccineByPet =
      <int, NextVaccineInfo?>{};

  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  String _typeFilter = 'Semua';

  List<PetModel> get pets => List<PetModel>.unmodifiable(_pets);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get typeFilter => _typeFilter;
  bool get hasData => _pets.isNotEmpty;

  List<PetModel> get filteredPets {
    final String query = _searchQuery.trim().toLowerCase();
    return _pets.where((PetModel pet) {
      final bool matchesQuery =
          query.isEmpty ||
          pet.petName.toLowerCase().contains(query) ||
          pet.ownerName.toLowerCase().contains(query);
      final bool matchesType =
          _typeFilter == 'Semua' ||
          (_typeFilter == PetModel.otherPetType
              ? pet.petType == PetModel.otherPetType ||
                    !PetModel.petTypes.contains(pet.petType)
              : pet.petType == _typeFilter);
      return matchesQuery && matchesType;
    }).toList();
  }

  List<PetModel> get petsWithUpcomingVaccine {
    final List<PetModel> result = _pets
        .where((PetModel pet) => nextVaccineForPet(pet) != null)
        .toList();
    result.sort((PetModel a, PetModel b) {
      final DateTime? dateA = nextVaccineForPet(a)?.date;
      final DateTime? dateB = nextVaccineForPet(b)?.date;
      if (dateA == null || dateB == null) {
        return 0;
      }
      return dateA.compareTo(dateB);
    });
    return result;
  }

  List<VaccineReminder> get vaccineReminders {
    final List<VaccineReminder> reminders = <VaccineReminder>[];
    for (final PetModel pet in _pets) {
      final NextVaccineInfo? next = nextVaccineForPet(pet);
      if (next != null) {
        reminders.add(VaccineReminder(pet: pet, next: next));
      }
    }
    reminders.sort(
      (VaccineReminder a, VaccineReminder b) =>
          a.next.date.compareTo(b.next.date),
    );
    return reminders;
  }

  int get soonVaccineCount => vaccineReminders
      .where((VaccineReminder reminder) => reminder.isDueSoon)
      .length;

  Future<void> loadData({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final List<PetModel> pets = await _db.getPets();
      final List<MedicalRecordModel> records = await _db.getAllMedicalRecords();
      _pets = pets;
      _records = records;
      _rebuildCaches();
      _error = null;
    } catch (_) {
      _error = 'Data pasien gagal dimuat. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }
    _searchQuery = value;
    notifyListeners();
  }

  void setTypeFilter(String value) {
    if (_typeFilter == value) {
      return;
    }
    _typeFilter = value;
    notifyListeners();
  }

  PetModel? petById(int id) {
    for (final PetModel pet in _pets) {
      if (pet.id == id) {
        return pet;
      }
    }
    return null;
  }

  List<MedicalRecordModel> recordsForPet(int petId) {
    return List<MedicalRecordModel>.unmodifiable(
      _recordsByPet[petId] ?? const <MedicalRecordModel>[],
    );
  }

  MedicalRecordModel? latestVaccineForPet(int petId) {
    return ClinicBusinessLogic.latestVaccineRecord(recordsForPet(petId));
  }

  NextVaccineInfo? nextVaccineForPet(PetModel pet) {
    if (pet.id == null) {
      return null;
    }
    return _nextVaccineByPet[pet.id!];
  }

  NextVaccineInfo? nextVaccineForPetId(int petId) => _nextVaccineByPet[petId];

  Future<void> savePet(PetModel pet) async {
    if (pet.id == null) {
      await _db.insertPet(pet);
    } else {
      await _db.updatePet(pet);
    }
    await loadData(showLoading: false);
  }

  Future<void> deletePet(int id) async {
    await _db.deletePet(id);
    await loadData(showLoading: false);
  }

  /// Menambah rekam medis lalu menjadwalkan notifikasi vaksin berikutnya.
  Future<NextVaccineInfo?> addMedicalRecord(MedicalRecordModel record) async {
    await _db.insertMedicalRecord(record);
    await loadData(showLoading: false);

    final PetModel? pet = petById(record.petId);
    final NextVaccineInfo? next = nextVaccineForPetId(record.petId);
    if (record.hasVaccine && pet != null && pet.id != null && next != null) {
      try {
        await NotificationService.instance.scheduleVaccineReminder(
          petId: pet.id!,
          petName: pet.petName,
          next: next,
        );
      } catch (_) {
        // Notifikasi bersifat bonus; kegagalan tidak boleh membatalkan data.
      }
    }
    return next;
  }

  void _rebuildCaches() {
    _recordsByPet.clear();
    for (final MedicalRecordModel record in _records) {
      _recordsByPet
          .putIfAbsent(record.petId, () => <MedicalRecordModel>[])
          .add(record);
    }

    _nextVaccineByPet.clear();
    for (final PetModel pet in _pets) {
      if (pet.id == null) {
        continue;
      }
      _nextVaccineByPet[pet.id!] = ClinicBusinessLogic.nextVaccineFromRecords(
        _recordsByPet[pet.id!] ?? const <MedicalRecordModel>[],
      );
    }
  }
}
