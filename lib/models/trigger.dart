import 'package:flutter/foundation.dart';

class Trigger {
  final int? id;
  final int userId;
  final String pollutant;
  final double threshold;
  final String severity;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Trigger({
    this.id,
    required this.userId,
    required this.pollutant,
    required this.threshold,
    this.severity = 'high',
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Trigger.fromJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      print('Trigger.fromJson: $json');
    }

    // Si le JSON contient une clé 'trigger', c'est peut-être un objet enveloppé
    if (json.containsKey('trigger') && json['trigger'] is Map<String, dynamic>) {
      json = json['trigger'] as Map<String, dynamic>;
      if (kDebugMode) {
        print('Unwrapped trigger object: $json');
      }
    }

    // Extraire le polluant, qui peut être sous 'pollutant' ou 'parameter'
    String pollutantValue = '';
    if (json.containsKey('pollutant') && json['pollutant'] != null) {
      pollutantValue = json['pollutant'].toString();
      if (kDebugMode) {
        print('Found pollutant: $pollutantValue');
      }
    } else if (json.containsKey('parameter') && json['parameter'] != null) {
      pollutantValue = json['parameter'].toString();
      if (kDebugMode) {
        print('Found parameter: $pollutantValue');
      }
    } else {
      if (kDebugMode) {
        print('No pollutant or parameter found in JSON');
      }
    }

    // Extraire le seuil
    double thresholdValue = 0.0;
    if (json.containsKey('threshold') && json['threshold'] != null) {
      if (json['threshold'] is String) {
        thresholdValue = double.parse(json['threshold']);
      } else if (json['threshold'] is int) {
        thresholdValue = json['threshold'].toDouble();
      } else if (json['threshold'] is double) {
        thresholdValue = json['threshold'];
      }
      if (kDebugMode) {
        print('Found threshold: $thresholdValue');
      }
    } else {
      if (kDebugMode) {
        print('No threshold found in JSON');
      }
    }

    return Trigger(
      id: json['id'],
      userId: json['user_id'] ?? 0,
      pollutant: pollutantValue,
      threshold: thresholdValue,
      severity: json['severity'] ?? 'high',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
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
      'parameter': pollutant,  // Utiliser 'parameter' car c'est ce que l'API attend réellement
      'threshold': threshold,
      'severity': severity,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'parameter': pollutant,  // Utiliser 'parameter' car c'est ce que l'API attend réellement
      'threshold': threshold,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'threshold': threshold,
      'severity': severity,
    };
  }

  Trigger copyWith({
    int? id,
    int? userId,
    String? pollutant,
    double? threshold,
    String? severity,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trigger(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      pollutant: pollutant ?? this.pollutant,
      threshold: threshold ?? this.threshold,
      severity: severity ?? this.severity,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
