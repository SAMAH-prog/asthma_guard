import 'package:flutter/foundation.dart';

class User {
  final int? id;
  final String userName;
  final String email;
  final double latitude;
  final double longitude;
  final String locationName;
  final String? asthmaSeverity;
  final DateTime? dateOfBirth;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    this.id,
    required this.userName,
    required this.email,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    this.asthmaSeverity,
    this.dateOfBirth,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Afficher la structure JSON pour le débogage
    debugPrint('USER JSON: $json');

    // Extraire les coordonnées de latitude et longitude
    double? lat;
    double? lng;

    // Vérifier si les coordonnées sont directement dans l'objet ou dans un sous-objet 'location'
    if (json.containsKey('location') && json['location'] is Map) {
      final location = json['location'] as Map<String, dynamic>;
      lat = location['lat'] is String
          ? double.parse(location['lat'])
          : location['lat']?.toDouble();
      lng = location['lng'] is String
          ? double.parse(location['lng'])
          : location['lng']?.toDouble();
    } else {
      lat = json['latitude'] is String
          ? double.parse(json['latitude'])
          : json['latitude']?.toDouble();
      lng = json['longitude'] is String
          ? double.parse(json['longitude'])
          : json['longitude']?.toDouble();
    }

    return User(
      id: json['id'],
      userName: json['user_name'],
      email: json['email'],
      latitude: lat ?? 0.0, // Valeur par défaut si null
      longitude: lng ?? 0.0, // Valeur par défaut si null
      locationName: json['location_name'],
      asthmaSeverity: json['asthma_severity'],
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'])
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
      'user_name': userName,
      'email': email,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
      'asthma_severity': asthmaSeverity,
      'date_of_birth': dateOfBirth?.toIso8601String().split('T')[0],
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? userName,
    String? email,
    double? latitude,
    double? longitude,
    String? locationName,
    String? asthmaSeverity,
    DateTime? dateOfBirth,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      asthmaSeverity: asthmaSeverity ?? this.asthmaSeverity,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
