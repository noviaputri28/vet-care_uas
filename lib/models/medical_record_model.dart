import '../utils/date_only.dart';

/// Catatan pemeriksaan dan vaksinasi milik satu hewan.
class MedicalRecordModel {
  const MedicalRecordModel({
    this.id,
    required this.petId,
    required this.examDate,
    this.complaint = '',
    this.diagnosis = '',
    this.notes = '',
    this.vaccineType = vaccineNone,
    this.vaccineDate,
    this.createdAt,
  });

  final int? id;
  final int petId;
  final DateTime examDate;
  final String complaint;
  final String diagnosis;
  final String notes;

  /// Kode vaksin: `none`, `dose1`, `dose2`, `dose3`, atau `booster`.
  final String vaccineType;
  final DateTime? vaccineDate;
  final DateTime? createdAt;

  static const String vaccineNone = 'none';
  static const String vaccineDose1 = 'dose1';
  static const String vaccineDose2 = 'dose2';
  static const String vaccineDose3 = 'dose3';
  static const String vaccineBooster = 'booster';

  bool get hasVaccine => vaccineType != vaccineNone && vaccineDate != null;

  MedicalRecordModel copyWith({
    int? id,
    int? petId,
    DateTime? examDate,
    String? complaint,
    String? diagnosis,
    String? notes,
    String? vaccineType,
    DateTime? vaccineDate,
    DateTime? createdAt,
  }) {
    return MedicalRecordModel(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      examDate: examDate ?? this.examDate,
      complaint: complaint ?? this.complaint,
      diagnosis: diagnosis ?? this.diagnosis,
      notes: notes ?? this.notes,
      vaccineType: vaccineType ?? this.vaccineType,
      vaccineDate: vaccineDate ?? this.vaccineDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'pet_id': petId,
      'exam_date': isoDate(examDate),
      'complaint': complaint,
      'diagnosis': diagnosis,
      'notes': notes,
      'vaccine_type': vaccineType,
      'vaccine_date': vaccineDate != null ? isoDate(vaccineDate!) : null,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory MedicalRecordModel.fromMap(Map<String, dynamic> map) {
    return MedicalRecordModel(
      id: map['id'] as int?,
      petId: map['pet_id'] as int,
      examDate: DateTime.parse(map['exam_date'] as String),
      complaint: map['complaint'] as String? ?? '',
      diagnosis: map['diagnosis'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      vaccineType: map['vaccine_type'] as String? ?? vaccineNone,
      vaccineDate: map['vaccine_date'] != null
          ? DateTime.tryParse(map['vaccine_date'] as String)
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'] as String)
          : null,
    );
  }

  Map<String, Object?> toJson() => toMap();

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) =>
      MedicalRecordModel.fromMap(json);
}
