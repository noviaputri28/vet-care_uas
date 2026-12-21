import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/appointment_model.dart';
import '../models/medical_record_model.dart';
import '../models/pet_model.dart';
import '../utils/date_only.dart';
import 'clinic_business_logic.dart';

/// Akses database lokal SQLite (offline-first).
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'vetcare.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    return _database ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final String path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (Database db, int version) async {
        await _createTables(db);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE pets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_name TEXT NOT NULL,
        owner_phone TEXT NOT NULL,
        owner_address TEXT NOT NULL DEFAULT '',
        pet_name TEXT NOT NULL,
        pet_type TEXT NOT NULL,
        birth_date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pet_id INTEGER NOT NULL,
        appointment_date TEXT NOT NULL,
        slot_time TEXT NOT NULL,
        visit_type TEXT NOT NULL,
        complaint TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'Terjadwal',
        created_at TEXT NOT NULL,
        FOREIGN KEY (pet_id) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE medical_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pet_id INTEGER NOT NULL,
        exam_date TEXT NOT NULL,
        complaint TEXT NOT NULL DEFAULT '',
        diagnosis TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        vaccine_type TEXT NOT NULL DEFAULT 'none',
        vaccine_date TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (pet_id) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_appointments_date ON appointments (appointment_date)',
    );
    await db.execute(
      'CREATE INDEX idx_records_pet ON medical_records (pet_id)',
    );
  }

  // ---------------------------------------------------------------------
  // Pets
  // ---------------------------------------------------------------------

  Future<List<PetModel>> getPets() async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'pets',
      orderBy: 'pet_name COLLATE NOCASE ASC',
    );
    return rows.map(PetModel.fromMap).toList();
  }

  Future<PetModel?> getPetById(int id) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'pets',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return PetModel.fromMap(rows.first);
  }

  Future<int> insertPet(PetModel pet) async {
    final Database db = await database;
    return db.insert('pets', pet.toMap());
  }

  Future<void> updatePet(PetModel pet) async {
    final Database db = await database;
    final Map<String, Object?> values = pet.toMap()..remove('id');
    await db.update(
      'pets',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[pet.id],
    );
  }

  Future<void> deletePet(int id) async {
    final Database db = await database;
    await db.delete('pets', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  // ---------------------------------------------------------------------
  // Appointments
  // ---------------------------------------------------------------------

  String get _appointmentSelect => '''
    SELECT a.*, p.pet_name AS pet_name, p.pet_type AS pet_type,
           p.owner_name AS owner_name
    FROM appointments a
    INNER JOIN pets p ON p.id = a.pet_id
  ''';

  Future<List<AppointmentModel>> getAppointmentsForDate(DateTime date) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.rawQuery(
      '$_appointmentSelect WHERE a.appointment_date = ? '
      'ORDER BY a.slot_time ASC',
      <Object?>[isoDate(date)],
    );
    return rows.map(AppointmentModel.fromMap).toList();
  }

  Future<AppointmentModel?> getAppointmentById(int id) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.rawQuery(
      '$_appointmentSelect WHERE a.id = ? LIMIT 1',
      <Object?>[id],
    );
    if (rows.isEmpty) {
      return null;
    }
    return AppointmentModel.fromMap(rows.first);
  }

  Future<Set<String>> getBookedSlots(
    DateTime date, {
    int? excludeAppointmentId,
  }) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'appointments',
      columns: <String>['slot_time'],
      where: excludeAppointmentId != null
          ? 'appointment_date = ? AND status != ? AND id != ?'
          : 'appointment_date = ? AND status != ?',
      whereArgs: excludeAppointmentId != null
          ? <Object?>[
              isoDate(date),
              AppointmentModel.statusCancelled,
              excludeAppointmentId,
            ]
          : <Object?>[isoDate(date), AppointmentModel.statusCancelled],
    );
    return rows
        .map((Map<String, Object?> row) => row['slot_time'] as String)
        .toSet();
  }

  Future<int> insertAppointment(AppointmentModel appointment) async {
    final Database db = await database;
    return db.insert('appointments', appointment.toMap());
  }

  /// Menyimpan janji temu baru atau perubahan jadwal dalam satu transaksi,
  /// sekaligus memastikan tidak terjadi jadwal ganda pada slot yang sama.
  Future<int> saveAppointmentBooking(
    AppointmentModel appointment, {
    int? excludeAppointmentId,
  }) async {
    final Database db = await database;
    return db.transaction<int>((Transaction txn) async {
      final bool isEdit = appointment.id != null;
      final String conflictWhere = isEdit
          ? 'appointment_date = ? AND slot_time = ? AND status != ? AND id != ?'
          : 'appointment_date = ? AND slot_time = ? AND status != ?';
      final List<Object?> conflictArgs = isEdit
          ? <Object?>[
              isoDate(appointment.date),
              appointment.slotTime,
              AppointmentModel.statusCancelled,
              appointment.id,
            ]
          : <Object?>[
              isoDate(appointment.date),
              appointment.slotTime,
              AppointmentModel.statusCancelled,
            ];
      final List<Map<String, Object?>> conflict = await txn.query(
        'appointments',
        columns: <String>['id'],
        where: conflictWhere,
        whereArgs: conflictArgs,
        limit: 1,
      );
      if (conflict.isNotEmpty) {
        throw SlotAlreadyBookedException(appointment.slotTime);
      }
      if (!isEdit) {
        return txn.insert('appointments', appointment.toMap());
      }
      final Map<String, Object?> values = appointment.toMap()..remove('id');
      await txn.update(
        'appointments',
        values,
        where: 'id = ?',
        whereArgs: <Object?>[appointment.id],
      );
      return appointment.id!;
    });
  }

  Future<void> updateAppointment(AppointmentModel appointment) async {
    final Database db = await database;
    final Map<String, Object?> values = appointment.toMap()..remove('id');
    await db.update(
      'appointments',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[appointment.id],
    );
  }

  Future<void> updateAppointmentStatus(int id, String status) async {
    final Database db = await database;
    await db.update(
      'appointments',
      <String, Object?>{'status': status},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> deleteAppointment(int id) async {
    final Database db = await database;
    await db.delete('appointments', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  // ---------------------------------------------------------------------
  // Medical records
  // ---------------------------------------------------------------------

  Future<List<MedicalRecordModel>> getAllMedicalRecords() async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'medical_records',
      orderBy: 'exam_date DESC, id DESC',
    );
    return rows.map(MedicalRecordModel.fromMap).toList();
  }

  Future<List<MedicalRecordModel>> getMedicalRecordsForPet(int petId) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'medical_records',
      where: 'pet_id = ?',
      whereArgs: <Object?>[petId],
      orderBy: 'exam_date DESC, id DESC',
    );
    return rows.map(MedicalRecordModel.fromMap).toList();
  }

  Future<int> insertMedicalRecord(MedicalRecordModel record) async {
    final Database db = await database;
    return db.insert('medical_records', record.toMap());
  }
}
