import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class OpenAQAirQuality {
  final DateTime dateTime;
  final Map<String, OpenAQParameter> parameters;
  final OpenAQLocation location;
  final String source;

  OpenAQAirQuality({
    required this.dateTime,
    required this.parameters,
    required this.location,
    required this.source,
  });

  factory OpenAQAirQuality.fromJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      print('OpenAQAirQuality.fromJson: $json');
    }

    // Créer un map pour stocker les paramètres
    final Map<String, OpenAQParameter> parameters = {};

    // Extraire les informations de localisation
    final double latitude = json['latitude'] ?? 0.0;
    final double longitude = json['longitude'] ?? 0.0;
    final String locationName = json['location_name'] ?? 'OpenAQ Station';

    OpenAQLocation location = OpenAQLocation(
      latitude: latitude,
      longitude: longitude,
      name: locationName,
    );

    // Parcourir les résultats pour extraire les paramètres
    if (json['results'] != null && json['results'] is List) {
      for (var result in json['results']) {
        if (result['measurements'] != null && result['measurements'] is List) {
          for (var measurement in result['measurements']) {
            final String paramName = measurement['parameter'] ?? 'unknown';
            final double value = (measurement['value'] ?? 0.0).toDouble();
            final String unit = measurement['unit'] ?? '';

            // Créer un objet OpenAQParameter
            parameters[paramName] = OpenAQParameter(
              value: value,
              unit: unit,
              parameterName: paramName,
            );

            if (kDebugMode) {
              print('Added parameter: $paramName = $value $unit');
            }
          }
        }
      }
    }

    // Si aucun paramètre n'a été trouvé, essayer un autre format
    if (parameters.isEmpty && json['measurements'] != null && json['measurements'] is List) {
      for (var measurement in json['measurements']) {
        final String paramName = measurement['parameter'] ?? 'unknown';
        final double value = (measurement['value'] ?? 0.0).toDouble();
        final String unit = measurement['unit'] ?? '';

        // Créer un objet OpenAQParameter
        parameters[paramName] = OpenAQParameter(
          value: value,
          unit: unit,
          parameterName: paramName,
        );

        if (kDebugMode) {
          print('Added parameter (alt format): $paramName = $value $unit');
        }
      }
    }

    // Extraire la date et l'heure
    DateTime dateTime = DateTime.now();
    if (json['results']?.isNotEmpty == true &&
        json['results'][0]['measurements']?.isNotEmpty == true &&
        json['results'][0]['measurements'][0]['lastUpdated'] != null) {
      try {
        dateTime = DateTime.parse(json['results'][0]['measurements'][0]['lastUpdated']);
      } catch (e) {
        if (kDebugMode) {
          print('Error parsing datetime: $e');
        }
      }
    }

    return OpenAQAirQuality(
      dateTime: dateTime,
      parameters: parameters,
      location: location,
      source: 'OpenAQ',
    );
  }

  // Méthode pour formater la date
  String getFormattedDate() {
    return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
  }

  // Méthode pour obtenir la valeur d'un paramètre spécifique
  double getParameterValue(String paramName) {
    return parameters[paramName]?.value ?? 0.0;
  }

  // Méthode pour vérifier si un paramètre est disponible
  bool hasParameter(String paramName) {
    return parameters.containsKey(paramName);
  }

  // Méthode pour obtenir tous les paramètres disponibles
  List<String> getAvailableParameters() {
    return parameters.keys.toList();
  }

  // Méthode pour convertir l'objet en JSON
  Map<String, dynamic> toJson() {
    return {
      'date': dateTime.toIso8601String(),
      'parameters': parameters.map((key, value) => MapEntry(key, value.toJson())),
      'location': location.toJson(),
      'source': source,
    };
  }
}

class OpenAQParameter {
  final double value;
  final String unit;
  final String parameterName;

  OpenAQParameter({
    required this.value,
    required this.unit,
    required this.parameterName,
  });

  // Méthode pour convertir l'objet en JSON
  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'unit': unit,
      'parameter_name': parameterName,
    };
  }

  // Méthode pour obtenir le nom d'affichage du paramètre
  String getDisplayName() {
    switch (parameterName) {
      case 'pm25': return 'PM2.5';
      case 'pm10': return 'PM10';
      case 'o3': return 'O₃';
      case 'no2': return 'NO₂';
      case 'so2': return 'SO₂';
      case 'co': return 'CO';
      case 'nox': return 'NOx';
      case 'no': return 'NO';
      default: return parameterName;
    }
  }
}

class OpenAQLocation {
  final double latitude;
  final double longitude;
  final String name;

  OpenAQLocation({
    required this.latitude,
    required this.longitude,
    required this.name,
  });

  // Méthode pour convertir l'objet en JSON
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'name': name,
    };
  }
}
