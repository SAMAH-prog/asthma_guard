import 'package:flutter/foundation.dart';

class Parameter {
  final int? id;
  final int? airQualityId; // Rendu optionnel
  final double? pm25;
  final double? pm10;
  final double? o3;
  final double? no2;
  final double? so2;
  final double? co;
  final double? bc;
  final double? nh3;
  final double? temperature;
  final double? humidity;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Parameter({
    this.id,
    this.airQualityId, // Rendu optionnel
    this.pm25,
    this.pm10,
    this.o3,
    this.no2,
    this.so2,
    this.co,
    this.bc,
    this.nh3,
    this.temperature,
    this.humidity,
    this.createdAt,
    this.updatedAt,
  });

  factory Parameter.fromJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      print('Parameter.fromJson: $json');
    }

    // Fonction pour extraire une valeur d'un paramètre, qu'il soit direct ou dans un objet avec 'value'
    dynamic extractValue(String key) {
      if (!json.containsKey(key)) return null;

      final value = json[key];
      if (value == null) return null;

      // Si la valeur est un objet avec une propriété 'value'
      if (value is Map && value.containsKey('value')) {
        return value['value'];
      }

      // Sinon, retourner la valeur directement
      return value;
    }

    return Parameter(
      id: json['id'],
      airQualityId: json['air_quality_id'],
      pm25: extractValue('pm25') != null ? _parseDouble(extractValue('pm25')) : null,
      pm10: extractValue('pm10') != null ? _parseDouble(extractValue('pm10')) : null,
      o3: extractValue('o3') != null ? _parseDouble(extractValue('o3')) : null,
      no2: extractValue('no2') != null ? _parseDouble(extractValue('no2')) : null,
      so2: extractValue('so2') != null ? _parseDouble(extractValue('so2')) : null,
      co: extractValue('co') != null ? _parseDouble(extractValue('co')) : null,
      bc: extractValue('bc') != null ? _parseDouble(extractValue('bc')) : null,
      nh3: extractValue('nh3') != null ? _parseDouble(extractValue('nh3')) : null,
      temperature: extractValue('temperature') != null ? _parseDouble(extractValue('temperature')) : null,
      humidity: extractValue('humidity') != null ? _parseDouble(extractValue('humidity')) : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is int) {
      return value.toDouble();
    } else if (value is double) {
      return value;
    } else if (value is String) {
      return double.parse(value);
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'air_quality_id': airQualityId,
      'pm25': pm25,
      'pm10': pm10,
      'o3': o3,
      'no2': no2,
      'so2': so2,
      'co': co,
      'bc': bc,
      'nh3': nh3,
      'temperature': temperature,
      'humidity': humidity,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    final Map<String, dynamic> data = {};

    // Format selon l'exemple de l'API et la réponse observée
    // Le backend convertit les unités comme suit:
    // - pm25 et pm10 restent en µg/m³
    // - o3 est converti de ppt à ppm (divisé par 1000)
    // - no2 est converti de mmol/mol à µmol/mol (multiplié par 1000)
    // - so2 est converti de ppt à ppm (divisé par 1000)
    // - co est converti de ppb à ppm (divisé par 1000)
    // - bc est converti de g/m³ à µg/m³ (multiplié par 1000000)
    // - temperature est convertie de K à °C (soustrait 273.15)
    // - humidity reste en %

    if (pm25 != null) data['pm25'] = {'value': pm25, 'unit': 'µg/m³'};
    if (pm10 != null) data['pm10'] = {'value': pm10, 'unit': 'µg/m³'};
    if (o3 != null) data['o3'] = {'value': o3, 'unit': 'ppt'};
    if (no2 != null) data['no2'] = {'value': no2, 'unit': 'mmol/mol'};
    if (so2 != null) data['so2'] = {'value': so2, 'unit': 'ppt'};
    if (co != null) data['co'] = {'value': co, 'unit': 'ppb'};
    if (bc != null) data['bc'] = {'value': bc, 'unit': 'g/m³'};
    if (nh3 != null) data['nh3'] = {'value': nh3, 'unit': 'µmol/mol'};
    if (temperature != null) data['temperature'] = {'value': temperature, 'unit': 'K'};
    if (humidity != null) data['humidity'] = {'value': humidity, 'unit': '%'};

    return data;
  }

  Parameter copyWith({
    int? id,
    int? airQualityId,
    double? pm25,
    double? pm10,
    double? o3,
    double? no2,
    double? so2,
    double? co,
    double? bc,
    double? nh3,
    double? temperature,
    double? humidity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Parameter(
      id: id ?? this.id,
      airQualityId: airQualityId ?? this.airQualityId,
      pm25: pm25 ?? this.pm25,
      pm10: pm10 ?? this.pm10,
      o3: o3 ?? this.o3,
      no2: no2 ?? this.no2,
      so2: so2 ?? this.so2,
      co: co ?? this.co,
      bc: bc ?? this.bc,
      nh3: nh3 ?? this.nh3,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
