import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/models/parameter.dart';

class AirQuality {
  final int? id;
  final int? userId;
  final DateTime date;
  final double latitude;
  final double longitude;
  final String? locationName;
  final String source;
  final double? riskScore;
  final String? predictionNotes;
  final Parameter? parameters;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  AirQuality({
    this.id,
    this.userId,
    required this.date,
    required this.latitude,
    required this.longitude,
    this.locationName,
    required this.source,
    this.riskScore,
    this.predictionNotes,
    this.parameters,
    this.createdAt,
    this.updatedAt,
  });

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    // Afficher le JSON pour le débogage
    if (kDebugMode) {
      print('AirQuality.fromJson: $json');
    }

    // Extraire les coordonnées de latitude et longitude
    double? lat;
    double? lng;

    // Vérifier si les coordonnées sont dans un objet 'location'
    if (json.containsKey('location') && json['location'] is Map) {
      final location = json['location'] as Map;
      if (location.containsKey('lat')) {
        lat = location['lat'] is String
            ? double.parse(location['lat'])
            : location['lat'].toDouble();
      }
      if (location.containsKey('lng')) {
        lng = location['lng'] is String
            ? double.parse(location['lng'])
            : location['lng'].toDouble();
      }
    } else {
      // Sinon, essayer de les extraire directement
      if (json.containsKey('latitude')) {
        lat = json['latitude'] is String
            ? double.parse(json['latitude'])
            : json['latitude'].toDouble();
      }
      if (json.containsKey('longitude')) {
        lng = json['longitude'] is String
            ? double.parse(json['longitude'])
            : json['longitude'].toDouble();
      }
    }

    // Extraire la date
    DateTime date;
    if (json['date'] != null) {
      try {
        date = DateTime.parse(json['date']);
      } catch (e) {
        if (kDebugMode) {
          print('Error parsing date: $e');
        }
        date = DateTime.now();
      }
    } else {
      date = DateTime.now();
    }

    // Extraire le score de risque
    double? riskScore;
    if (json['risk_score'] != null) {
      try {
        riskScore = json['risk_score'] is String
            ? double.parse(json['risk_score'])
            : json['risk_score'].toDouble();
      } catch (e) {
        if (kDebugMode) {
          print('Error parsing risk_score: $e');
        }
      }
    }

    return AirQuality(
      id: json['id'],
      userId: json['user_id'],
      date: date,
      latitude: lat ?? 0.0,
      longitude: lng ?? 0.0,
      locationName: json['location_name'],
      source: json['source'] ?? 'unknown',
      riskScore: riskScore,
      predictionNotes: json['prediction_notes'],
      parameters: json['parameters'] != null
          ? Parameter.fromJson(json['parameters'])
          : null,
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
      'date': date.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
      'source': source,
      'risk_score': riskScore,
      'prediction_notes': predictionNotes,
      'parameters': parameters?.toJson(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'date': date.toIso8601String(),
      'air_quality': {
        'latitude': latitude,
        'longitude': longitude,
        'location_name': locationName,
        'source': source,
        'prediction_notes': predictionNotes,
        'parameters': parameters?.toCreateJson(),
      },
    };
  }

  AirQuality copyWith({
    int? id,
    int? userId,
    DateTime? date,
    double? latitude,
    double? longitude,
    String? locationName,
    String? source,
    double? riskScore,
    String? predictionNotes,
    Parameter? parameters,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AirQuality(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      source: source ?? this.source,
      riskScore: riskScore ?? this.riskScore,
      predictionNotes: predictionNotes ?? this.predictionNotes,
      parameters: parameters ?? this.parameters,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
