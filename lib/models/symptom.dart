import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/models/air_quality.dart';
import 'package:asthmaguard2/models/medication_log.dart';

class Symptom {
  final int? id;
  final int userId;
  final String symptom;
  final int airQualityId;
  final AirQuality? airQuality;
  final int severity;
  final String? notes;
  final DateTime reportedAt;
  final MedicationLog? medicationLog;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Symptom({
    this.id,
    required this.userId,
    required this.symptom,
    required this.airQualityId,
    this.airQuality,
    required this.severity,
    this.notes,
    required this.reportedAt,
    this.medicationLog,
    this.createdAt,
    this.updatedAt,
  });

  factory Symptom.fromJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      print('Symptom.fromJson: $json');
    }

    // Si le JSON contient une clé 'symptom', c'est peut-être un objet enveloppé
    if (json.containsKey('symptom') && json['symptom'] is Map<String, dynamic>) {
      json = json['symptom'] as Map<String, dynamic>;
    }

    // Traiter les logs de médicaments
    MedicationLog? medicationLog;
    if (json['medication_logs'] != null && json['medication_logs'] is List && json['medication_logs'].isNotEmpty) {
      // Prendre le premier log de médicament s'il y en a plusieurs
      medicationLog = MedicationLog.fromJson(json['medication_logs'][0]);

      if (kDebugMode) {
        print('Found medication_logs: ${json['medication_logs']}');
      }
    } else if (json['medication_log'] != null) {
      // Ou utiliser le log de médicament unique s'il existe
      medicationLog = MedicationLog.fromJson(json['medication_log']);

      if (kDebugMode) {
        print('Found medication_log: ${json['medication_log']}');
      }
    }

    // Extraire la date de signalement
    DateTime reportedAt;
    if (json['reported_at'] != null) {
      try {
        reportedAt = DateTime.parse(json['reported_at']);

        if (kDebugMode) {
          print('Parsed reported_at: $reportedAt');
        }
      } catch (e) {
        reportedAt = DateTime.now();

        if (kDebugMode) {
          print('Error parsing reported_at: $e');
        }
      }
    } else {
      reportedAt = DateTime.now();

      if (kDebugMode) {
        print('No reported_at found, using current time');
      }
    }

    // Extraire l'ID de la qualité de l'air
    int airQualityId = 0;
    if (json['air_quality_id'] != null) {
      airQualityId = json['air_quality_id'] is String
          ? int.parse(json['air_quality_id'])
          : json['air_quality_id'];
    } else if (json['air_quality'] != null && json['air_quality'] is Map && json['air_quality']['id'] != null) {
      airQualityId = json['air_quality']['id'] is String
          ? int.parse(json['air_quality']['id'])
          : json['air_quality']['id'];
    }

    // Extraire l'ID de l'utilisateur
    int userId = 0;
    if (json['user_id'] != null) {
      userId = json['user_id'] is String
          ? int.parse(json['user_id'])
          : json['user_id'];
    }

    return Symptom(
      id: json['id'],
      userId: userId,
      symptom: json['symptom'],
      airQualityId: airQualityId,
      airQuality: json['air_quality'] != null
          ? AirQuality.fromJson(json['air_quality'])
          : null,
      severity: json['severity'],
      notes: json['notes'],
      reportedAt: reportedAt,
      medicationLog: medicationLog,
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
      'symptom': symptom,
      'air_quality_id': airQualityId,
      'air_quality': airQuality?.toJson(),
      'severity': severity,
      'notes': notes,
      'reported_at': reportedAt.toIso8601String(),
      'medication_log': medicationLog?.toJson(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    // Format selon l'exemple de l'API
    final Map<String, dynamic> data = {
      'symptom': symptom,
      'severity': severity,
      'reported_at': reportedAt.toIso8601String(),
    };

    // Ajouter les notes si elles existent
    if (notes != null && notes!.isNotEmpty) {
      data['notes'] = notes;
    }

    // Ajouter les informations de qualité d'air si elles existent
    if (airQuality != null) {
      data['air_quality'] = {
        'date': airQuality!.date.toIso8601String(),
        'latitude': airQuality!.latitude,
        'longitude': airQuality!.longitude,
        'location_name': airQuality!.locationName ?? '',
        'source': airQuality!.source,
      };

      // Ajouter les paramètres de qualité d'air si ils existent
      if (airQuality!.parameters != null) {
        data['parameters'] = airQuality!.parameters!.toCreateJson();
      }
    }

    // Ajouter les informations de médicament si elles existent
    if (medicationLog != null) {
      data['medication_log'] = {
        'dosage': medicationLog!.dosage ?? '',
        'taken_at': medicationLog!.takenAt.toIso8601String(),
        'notes': medicationLog!.notes ?? '',
      };
    }

    return data;
  }

  Symptom copyWith({
    int? id,
    int? userId,
    String? symptom,
    int? airQualityId,
    AirQuality? airQuality,
    int? severity,
    String? notes,
    DateTime? reportedAt,
    MedicationLog? medicationLog,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Symptom(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      symptom: symptom ?? this.symptom,
      airQualityId: airQualityId ?? this.airQualityId,
      airQuality: airQuality ?? this.airQuality,
      severity: severity ?? this.severity,
      notes: notes ?? this.notes,
      reportedAt: reportedAt ?? this.reportedAt,
      medicationLog: medicationLog ?? this.medicationLog,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
