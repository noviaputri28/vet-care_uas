import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'clinic_business_logic.dart';

/// Layanan notifikasi lokal pengingat jadwal vaksin.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'vetcare_vaccine_reminder';
  static const String _channelName = 'Pengingat Vaksin';
  static const String _channelDescription =
      'Pengingat jadwal vaksin berikutnya untuk pasien VetCare.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (_initialized) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      try {
        final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        // Gunakan zona waktu bawaan bila platform tidak menyediakannya.
      }
      const InitializationSettings settings = InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  Future<bool> requestPermission() async {
    try {
      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final bool? granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      color: AppColors.primary,
    ),
  );

  /// Menampilkan notifikasi uji secara langsung.
  Future<bool> showTestNotification({
    required String petName,
    required String vaccineLabel,
    required DateTime date,
  }) async {
    await init();
    if (!_initialized) {
      return false;
    }
    final bool granted = await requestPermission();
    if (!granted) {
      return false;
    }
    try {
      await _plugin.show(
        id: 9001,
        title: 'Pengingat Vaksin $petName',
        body:
            '$vaccineLabel dijadwalkan pada ${AppDateFormatters.longDate(date)}.',
        notificationDetails: _details,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Menjadwalkan pengingat pada pukul 09.00 di tanggal vaksin berikutnya.
  Future<bool> scheduleVaccineReminder({
    required int petId,
    required String petName,
    required NextVaccineInfo next,
  }) async {
    await init();
    if (!_initialized) {
      return false;
    }
    try {
      final tz.TZDateTime scheduledDate = tz.TZDateTime(
        tz.local,
        next.date.year,
        next.date.month,
        next.date.day,
        9,
      );
      if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
        return false;
      }
      await requestPermission();
      await _plugin.zonedSchedule(
        id: 1000 + petId,
        title: 'Jadwal vaksin $petName',
        body:
            '${next.label} dijadwalkan pada ${AppDateFormatters.longDate(next.date)}.',
        scheduledDate: scheduledDate,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
