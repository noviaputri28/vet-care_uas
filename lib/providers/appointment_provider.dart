import 'package:flutter/foundation.dart';

import '../models/appointment_model.dart';
import '../services/clinic_business_logic.dart';
import '../services/database_helper.dart';
import '../utils/date_only.dart';

/// State management janji temu dan ketersediaan slot.
class AppointmentProvider extends ChangeNotifier {
  AppointmentProvider({DatabaseHelper? database})
    : _db = database ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  List<AppointmentModel> _todayAppointments = <AppointmentModel>[];
  bool _isLoading = true;
  String? _error;
  DateTime _today = dateOnly(DateTime.now());

  List<AppointmentModel> get todayAppointments =>
      List<AppointmentModel>.unmodifiable(_todayAppointments);
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get today => _today;

  int get bookedCountToday => _todayAppointments
      .where((AppointmentModel appointment) => appointment.locksSlot)
      .length;

  int get totalSlots => ClinicBusinessLogic.generateTimeSlots().length;

  int get availableSlotsToday {
    final int available = totalSlots - bookedCountToday;
    return available < 0 ? 0 : available;
  }

  Future<void> loadTodayAppointments() async {
    _today = dateOnly(DateTime.now());
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _todayAppointments = await _db.getAppointmentsForDate(_today);
      _error = null;
    } catch (_) {
      _todayAppointments = <AppointmentModel>[];
      _error = 'Data janji temu gagal dimuat. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AppointmentModel?> getAppointmentById(int id) {
    return _db.getAppointmentById(id);
  }

  Future<Set<String>> fetchBookedSlots(
    DateTime date, {
    int? excludeAppointmentId,
  }) {
    return _db.getBookedSlots(date, excludeAppointmentId: excludeAppointmentId);
  }

  /// Menyimpan booking baru. Melempar [SlotAlreadyBookedException] bila slot
  /// sudah dipesan.
  Future<void> createAppointment(AppointmentModel appointment) async {
    await _db.saveAppointmentBooking(appointment);
    await loadTodayAppointments();
  }

  /// Mengubah jadwal janji temu yang sudah ada.
  Future<void> rescheduleAppointment(AppointmentModel appointment) async {
    await _db.saveAppointmentBooking(
      appointment,
      excludeAppointmentId: appointment.id,
    );
    await loadTodayAppointments();
  }

  Future<void> updateStatus(int id, String status) async {
    await _db.updateAppointmentStatus(id, status);
    await loadTodayAppointments();
  }

  Future<void> deleteAppointment(int id) async {
    await _db.deleteAppointment(id);
    await loadTodayAppointments();
  }
}
