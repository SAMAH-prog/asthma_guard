import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/models/air_quality.dart';
import 'package:asthmaguard2/models/parameter.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for fetching air quality data from OpenAQ API
class OpenAQService {
  static const String _baseUrl = 'https://api.openaq.org/v2/measurements';

  /// Fetch air quality data from OpenAQ API based on coordinates
  Future<Map<String, dynamic>> fetchAirQuality({
    required double latitude,
    required double longitude,
    int radius = 10000,
    int limit = 10,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?limit=$limit&coordinates=$latitude,$longitude&radius=$radius&order_by=date&sort=desc',
      );

      if (kDebugMode) {
        print('Fetching air quality from: $url');
      }

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (kDebugMode) {
          print('OpenAQ response received: ${data['meta']['found']} measurements found');
        }

        return data;
      } else {
        throw Exception('Failed to fetch data: Status ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching air quality data: $e');
      }
      throw Exception('Error fetching air quality data: $e');
    }
  }

  /// Get user location from storage or AuthProvider
  Future<Map<String, dynamic>> getUserLocation(AuthProvider authProvider) async {
    try {
      // First try to get location from the authenticated user
      if (authProvider.user != null) {
        String? city;

        // Extract city from locationName
        final locationName = authProvider.user!.locationName;
        if (locationName.isNotEmpty) {
          final locationParts = locationName.split(',');
          if (locationParts.isNotEmpty) {
            city = locationParts[0].trim();
          }
        }

        return {
          'latitude': authProvider.user!.latitude,
          'longitude': authProvider.user!.longitude,
          'locationName': authProvider.user!.locationName,
          'city': city,
        };
      }

      // If no authenticated user, try to get from shared preferences
      final prefs = await SharedPreferences.getInstance();
      final latitude = prefs.getDouble('user_latitude');
      final longitude = prefs.getDouble('user_longitude');
      final locationName = prefs.getString('user_location_name');

      if (latitude != null && longitude != null) {
        String? city;

        // Extract city from locationName if available
        if (locationName != null) {
          final locationParts = locationName.split(',');
          if (locationParts.isNotEmpty) {
            city = locationParts[0].trim();
          }
        }

        return {
          'latitude': latitude,
          'longitude': longitude,
          'locationName': locationName ?? 'Unknown location',
          'city': city,
        };
      }

      // If no location found, use a default location
      return {
        'latitude': 48.8566, // Paris as default
        'longitude': 2.3522,
        'locationName': 'Default location',
        'city': 'Paris',
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error getting user location: $e');
      }

      // Return default location in case of error
      return {
        'latitude': 48.8566, // Paris as default
        'longitude': 2.3522,
        'locationName': 'Default location',
        'city': 'Paris',
      };
    }
  }

  /// Convert OpenAQ data to AirQuality model
  AirQuality convertToAirQuality(Map<String, dynamic> openAQData, Map<String, dynamic> locationData) {
    // Extract measurements from the response
    final measurements = openAQData['results'] as List<dynamic>;

    // Create a Parameter object with the measurements
    final parameters = _createParametersFromMeasurements(measurements);

    // Create an AirQuality object
    return AirQuality(
      date: DateTime.now(),
      latitude: locationData['latitude'],
      longitude: locationData['longitude'],
      locationName: locationData['locationName'],
      source: 'OpenAQ',
      parameters: parameters,
      predictionNotes: 'Data from OpenAQ API',
    );
  }

  /// Create Parameter object from OpenAQ measurements
  Parameter _createParametersFromMeasurements(List<dynamic> measurements) {
    double? pm25, pm10, o3, no2, so2, co, bc, nh3;

    // Extract values for each parameter
    for (var measurement in measurements) {
      final parameter = measurement['parameter'];
      final value = measurement['value'];

      switch (parameter) {
        case 'pm25':
          pm25 = value.toDouble();
          break;
        case 'pm10':
          pm10 = value.toDouble();
          break;
        case 'o3':
          o3 = value.toDouble();
          break;
        case 'no2':
          no2 = value.toDouble();
          break;
        case 'so2':
          so2 = value.toDouble();
          break;
        case 'co':
          co = value.toDouble();
          break;
        case 'bc':
          bc = value.toDouble();
          break;
        case 'nh3':
          nh3 = value.toDouble();
          break;
      }
    }

    return Parameter(
      pm25: pm25,
      pm10: pm10,
      o3: o3,
      no2: no2,
      so2: so2,
      co: co,
      bc: bc,
      nh3: nh3,
    );
  }

  /// Format air quality data for risk API
  Map<String, dynamic> formatForRiskApi(AirQuality airQuality) {
    final Map<String, dynamic> parameters = {};

    // Add parameters if they exist
    if (airQuality.parameters != null) {
      if (airQuality.parameters!.pm25 != null) {
        parameters['pm25'] = {
          'value': airQuality.parameters!.pm25,
          'unit': 'µg/m³',
        };
      }

      if (airQuality.parameters!.pm10 != null) {
        parameters['pm10'] = {
          'value': airQuality.parameters!.pm10,
          'unit': 'µg/m³',
        };
      }

      if (airQuality.parameters!.o3 != null) {
        parameters['o3'] = {
          'value': airQuality.parameters!.o3,
          'unit': 'ppm',
        };
      }

      if (airQuality.parameters!.no2 != null) {
        parameters['no2'] = {
          'value': airQuality.parameters!.no2,
          'unit': 'ppm',
        };
      }

      if (airQuality.parameters!.so2 != null) {
        parameters['so2'] = {
          'value': airQuality.parameters!.so2,
          'unit': 'ppm',
        };
      }

      if (airQuality.parameters!.co != null) {
        parameters['co'] = {
          'value': airQuality.parameters!.co,
          'unit': 'ppm',
        };
      }

      if (airQuality.parameters!.bc != null) {
        parameters['bc'] = {
          'value': airQuality.parameters!.bc,
          'unit': 'µg/m³',
        };
      }

      if (airQuality.parameters!.nh3 != null) {
        parameters['nh3'] = {
          'value': airQuality.parameters!.nh3,
          'unit': 'ppm',
        };
      }
    }

    return {
      'latitude': airQuality.latitude,
      'longitude': airQuality.longitude,
      'location_name': airQuality.locationName ?? 'Unknown location',
      'source': airQuality.source,
      'prediction_notes': airQuality.predictionNotes ?? 'Generated from OpenAQ data',
      'parameters': parameters,
    };
  }
}
