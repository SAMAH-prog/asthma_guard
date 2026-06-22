class MedicationLog {
  final int? id;
  final int userId;
  final int? medicationListId;
  final int? symptomId;
  final String? dosage;
  final DateTime takenAt;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MedicationLog({
    this.id,
    required this.userId,
    this.medicationListId,
    this.symptomId,
    this.dosage,
    required this.takenAt,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory MedicationLog.fromJson(Map<String, dynamic> json) {
    return MedicationLog(
      id: json['id'],
      userId: json['user_id'],
      medicationListId: json['medication_list_id'],
      symptomId: json['symptom_id'],
      dosage: json['dosage'],
      takenAt: DateTime.parse(json['taken_at']),
      notes: json['notes'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'medication_list_id': medicationListId,
      'symptom_id': symptomId,
      'dosage': dosage,
      'taken_at': takenAt.toIso8601String(),
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'dosage': dosage,
      'taken_at': takenAt.toIso8601String(),
      'notes': notes,
    };
  }

  MedicationLog copyWith({
    int? id,
    int? userId,
    int? medicationListId,
    int? symptomId,
    String? dosage,
    DateTime? takenAt,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicationLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      medicationListId: medicationListId ?? this.medicationListId,
      symptomId: symptomId ?? this.symptomId,
      dosage: dosage ?? this.dosage,
      takenAt: takenAt ?? this.takenAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
