import '../utils/date_only.dart';

/// Data pemilik dan hewan peliharaan.
///
/// Data pemilik disimpan menyatu dengan hewan agar formulir pendaftaran
/// klinik tetap sederhana: setiap hewan memiliki satu pemilik.
class PetModel {
  const PetModel({
    this.id,
    required this.ownerName,
    required this.ownerPhone,
    this.ownerAddress = '',
    required this.petName,
    required this.petType,
    required this.birthDate,
    this.createdAt,
  });

  final int? id;
  final String ownerName;
  final String ownerPhone;
  final String ownerAddress;
  final String petName;
  final String petType;
  final DateTime birthDate;
  final DateTime? createdAt;

  static const String otherPetType = 'Lainnya';

  static const List<String> petTypes = <String>[
    'Kucing',
    'Anjing',
    'Kelinci',
    'Burung',
    otherPetType,
  ];

  PetModel copyWith({
    int? id,
    String? ownerName,
    String? ownerPhone,
    String? ownerAddress,
    String? petName,
    String? petType,
    DateTime? birthDate,
    DateTime? createdAt,
  }) {
    return PetModel(
      id: id ?? this.id,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      ownerAddress: ownerAddress ?? this.ownerAddress,
      petName: petName ?? this.petName,
      petType: petType ?? this.petType,
      birthDate: birthDate ?? this.birthDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'owner_name': ownerName,
      'owner_phone': ownerPhone,
      'owner_address': ownerAddress,
      'pet_name': petName,
      'pet_type': petType,
      'birth_date': isoDate(birthDate),
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory PetModel.fromMap(Map<String, dynamic> map) {
    return PetModel(
      id: map['id'] as int?,
      ownerName: map['owner_name'] as String? ?? '',
      ownerPhone: map['owner_phone'] as String? ?? '',
      ownerAddress: map['owner_address'] as String? ?? '',
      petName: map['pet_name'] as String? ?? '',
      petType: map['pet_type'] as String? ?? 'Lainnya',
      birthDate: DateTime.parse(map['birth_date'] as String),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'] as String)
          : null,
    );
  }

  Map<String, Object?> toJson() => toMap();

  factory PetModel.fromJson(Map<String, dynamic> json) =>
      PetModel.fromMap(json);
}
