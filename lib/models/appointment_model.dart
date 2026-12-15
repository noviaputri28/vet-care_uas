import '../utils/date_only.dart';

/// Janji temu pada slot waktu operasional klinik.
class AppointmentModel {
  const AppointmentModel({
    this.id,
    required this.petId,
    required this.date,
    required this.slotTime,
    this.visitType = visitTypeCheckup,
    this.complaint = '',
    this.status = statusScheduled,
    this.petName = '',
    this.petType = '',
    this.ownerName = '',
    this.createdAt,
  });

  final int? id;
  final int petId;
  final DateTime date;
  final String slotTime;
  final String visitType;
  final String complaint;
  final String status;

  /// Kolom hasil join untuk kebutuhan tampilan.
  final String petName;
  final String petType;
  final String ownerName;
  final DateTime? createdAt;

  static const String statusScheduled = 'Terjadwal';
  static const String statusDone = 'Selesai';
  static const String statusCancelled = 'Dibatalkan';

  static const String visitTypeCheckup = 'Pemeriksaan';
  static const String visitTypeVaccination = 'Vaksinasi';

  static const List<String> statuses = <String>[
    statusScheduled,
    statusDone,
    statusCancelled,
  ];

  static const List<String> visitTypes = <String>[
    visitTypeCheckup,
    visitTypeVaccination,
  ];

  bool get isScheduled => status == statusScheduled;
  bool get isDone => status == statusDone;
  bool get isCancelled => status == statusCancelled;

  /// Slot tetap terkunci kecuali janji temu dibatalkan.
  bool get locksSlot => !isCancelled;

  AppointmentModel copyWith({
    int? id,
    int? petId,
    DateTime? date,
    String? slotTime,
    String? visitType,
    String? complaint,
    String? status,
    String? petName,
    String? petType,
    String? ownerName,
    DateTime? createdAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      date: date ?? this.date,
      slotTime: slotTime ?? this.slotTime,
      visitType: visitType ?? this.visitType,
      complaint: complaint ?? this.complaint,
      status: status ?? this.status,
      petName: petName ?? this.petName,
      petType: petType ?? this.petType,
      ownerName: ownerName ?? this.ownerName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'pet_id': petId,
      'appointment_date': isoDate(date),
      'slot_time': slotTime,
      'visit_type': visitType,
      'complaint': complaint,
      'status': status,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'] as int?,
      petId: map['pet_id'] as int,
      date: DateTime.parse(map['appointment_date'] as String),
      slotTime: map['slot_time'] as String? ?? '',
      visitType: map['visit_type'] as String? ?? visitTypeCheckup,
      complaint: map['complaint'] as String? ?? '',
      status: map['status'] as String? ?? statusScheduled,
      petName: map['pet_name'] as String? ?? '',
      petType: map['pet_type'] as String? ?? '',
      ownerName: map['owner_name'] as String? ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'] as String)
          : null,
    );
  }

  Map<String, Object?> toJson() => toMap();

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      AppointmentModel.fromMap(json);
}
