import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/air_quality_api.dart';
import 'package:asthmaguard2/models/air_quality.dart';
import 'package:asthmaguard2/models/parameter.dart';
import 'package:asthmaguard2/services/openaq_api_service.dart';
import 'package:asthmaguard2/services/openaq_adapter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';

enum AirQualityStatus {
  initial,
  loading,
  loaded,
  error,
}

class AirQualityProvider with ChangeNotifier {
  final AirQualityApi _airQualityApi;
  final OpenAQApiService? _openAQApiService;

  AirQualityStatus _status = AirQualityStatus.initial;
  List<AirQuality> _airQualities = [];
  DateTime _selectedDate = DateTime.now();
  Map<String, dynamic>? _riskScoreData;
  String? _errorMessage;

  AirQualityProvider(this._airQualityApi, {OpenAQApiService? openAQApiService})
      : _openAQApiService = openAQApiService;

  AirQualityStatus get status => _status;
  List<AirQuality> get airQualities => _airQualities;
  DateTime get selectedDate => _selectedDate;
  Map<String, dynamic>? get riskScoreData => _riskScoreData;
  String? get errorMessage => _errorMessage;

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  Future<void> fetchAirQualitiesByDay(DateTime date) async {
    try {
      _status = AirQualityStatus.loading;
      _errorMessage = null;
      notifyListeners();

      if (kDebugMode) {
        print('Fetching air qualities for date: ${date.toIso8601String()}');
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Try custom API first
      List<AirQuality> airQualities = [];
      try {
        airQualities = await _airQualityApi.getAirQualitiesByDay(
          date: date,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } catch (apiError) {
        if (kDebugMode) {
          print('Custom API failed, will fall back to OpenAQ: $apiError');
        }
      }

      // If no data from custom API, fall back to OpenAQ
      if (airQualities.isEmpty) {
        if (kDebugMode) {
          print('No data from custom API, falling back to OpenAQ');
        }
        airQualities = await _airQualityApi.getAirQualityFromOpenAQ(
          latitude: position.latitude,
          longitude: position.longitude,
        );

        // Calculate risk score for the first air quality record, if available
        if (airQualities.isNotEmpty) {
          final airQualityData = OpenAQAdapter.convertToRiskScoreFormat(airQualities.first);
          await calculateRiskScore(
            date: date,
            airQualityData: airQualityData,
          );
        }
      }

      if (kDebugMode) {
        print('Fetched ${airQualities.length} air quality records');
      }

      _airQualities = airQualities;
      _status = AirQualityStatus.loaded;
    } catch (e) {
      _status = AirQualityStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('Error fetching air qualities: $_errorMessage');
      }

      if (_errorMessage?.contains('No data available') == true) {
        _errorMessage = 'No air quality data available for the selected date. Please try another date or refresh.';
      }
    } finally {
      notifyListeners();
    }
  }

  /// Fetch air quality data for the current location using OpenAQ
  Future<void> fetchAirQualityForCurrentLocation() async {
    if (_openAQApiService == null) {
      _errorMessage = 'OpenAQ API service is not initialized';
      _status = AirQualityStatus.error;
      notifyListeners();
      return;
    }

    try {
      _status = AirQualityStatus.loading;
      notifyListeners();

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Get air quality data for this location
      await fetchAirQualityByLocation(position.latitude, position.longitude);
    } catch (e) {
      _status = AirQualityStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Fetch air quality data for a specific location using OpenAQ
  Future<void> fetchAirQualityByLocation(double latitude, double longitude) async {
    if (_openAQApiService == null) {
      _errorMessage = 'OpenAQ API service is not initialized';
      _status = AirQualityStatus.error;
      notifyListeners();
      return;
    }

    try {
      _status = AirQualityStatus.loading;
      notifyListeners();

      // Get air quality data from OpenAQ
      final openAQData = await _openAQApiService.getAirQualityByLocation(latitude, longitude);

      // Convert to our AirQuality model
      final airQuality = OpenAQAdapter.convertToAirQuality(openAQData);

      // Calculate risk score
      await calculateRiskScore(
        date: airQuality.date,
        airQualityData: OpenAQAdapter.convertToRiskScoreFormat(airQuality),
      );

      // Add to the list of air qualities
      if (_airQualities.isEmpty) {
        _airQualities = [airQuality];
      } else {
        // Replace the first element or add at the beginning
        _airQualities = [airQuality, ..._airQualities.skip(1)];
      }

      _status = AirQualityStatus.loaded;
    } catch (e) {
      _status = AirQualityStatus.error;
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  /// Search for locations by name using OpenAQ
  Future<List<Map<String, dynamic>>> searchLocationsByName(String name) async {
    if (_openAQApiService == null) {
      _errorMessage = 'OpenAQ API service is not initialized';
      _status = AirQualityStatus.error;
      notifyListeners();
      return [];
    }

    try {
      return await _openAQApiService.searchLocationsByName(name);
    } catch (e) {
      debugPrint('Error searching locations: $e');
      return [];
    }
  }

  Future<bool> calculateRiskScore({
    required DateTime date,
    required Map<String, dynamic> airQualityData,
  }) async {
    try {
      _status = AirQualityStatus.loading;
      notifyListeners();

      final riskScoreData = await _airQualityApi.calculateRiskScore(
        date: date,
        airQualityData: airQualityData,
      );

      _riskScoreData = riskScoreData;

      // Create a new AirQuality object from the response data
      if (riskScoreData.containsKey('risk_score')) {
        final airQuality = AirQuality(
          date: date,
          latitude: airQualityData['latitude'],
          longitude: airQualityData['longitude'],
          locationName: airQualityData['location_name'],
          source: airQualityData['source'],
          riskScore: riskScoreData['risk_score'] is String
              ? double.parse(riskScoreData['risk_score'])
              : riskScoreData['risk_score']?.toDouble(),
          predictionNotes: airQualityData['prediction_notes'],
          parameters: airQualityData.containsKey('parameters')
              ? _createParametersFromMap(airQualityData['parameters'])
              : null,
        );

        // Add or replace the AirQuality object in the list
        if (_airQualities.isEmpty) {
          _airQualities = [airQuality];
        } else {
          _airQualities = [airQuality, ..._airQualities.skip(1)];
        }
      }

      _status = AirQualityStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = AirQualityStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Utility method to create a Parameter object from a Map
  Parameter? _createParametersFromMap(Map<String, dynamic> parametersMap) {
    try {
      if (kDebugMode) {
        print('_createParametersFromMap: $parametersMap');
      }

      return Parameter.fromJson(parametersMap);
    } catch (e) {
      if (kDebugMode) {
        print('Error creating parameters: $e');
      }
      return null;
    }
  }

  /// Fetch air quality data using the user's location from AuthProvider
  Future<void> fetchAirQualityFromUserLocation(AuthProvider authProvider) async {
    if (_openAQApiService == null) {
      _errorMessage = 'OpenAQ API service is not initialized';
      _status = AirQualityStatus.error;
      notifyListeners();
      return;
    }

    try {
      _status = AirQualityStatus.loading;
      notifyListeners();

      // Get user location from AuthProvider
      final user = authProvider.user;
      if (user == null) {
        throw Exception('User is not authenticated');
      }

      // Extract city from location name
      String? city;
      if (user.locationName.isNotEmpty) {
        final locationParts = user.locationName.split(',');
        if (locationParts.isNotEmpty) {
          city = locationParts[0].trim();

          if (kDebugMode) {
            print('Extracted city from user location: $city');
          }

          // Try to get air quality data by city first
          try {
            final cityAirQualities = await _airQualityApi.getAirQualityFromOpenAQByCity(
              city: city,
            );

            if (cityAirQualities.isNotEmpty) {
              _airQualities = cityAirQualities;
              _status = AirQualityStatus.loaded;
              notifyListeners();
              return;
            }
          } catch (cityError) {
            if (kDebugMode) {
              print('Failed to get air quality by city, falling back to coordinates: $cityError');
            }
          }
        }
      }

      // Get air quality data for this location using coordinates
      await fetchAirQualityByLocation(user.latitude, user.longitude);
    } catch (e) {
      _status = AirQualityStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchOpenAQDataAndCalculateRisk(AuthProvider authProvider) async {
    try {
      _status = AirQualityStatus.loading;
      _errorMessage = null;
      notifyListeners();

      // Get user location from AuthProvider
      final user = authProvider.user;
      if (user == null) {
        throw Exception('User is not authenticated');
      }

      // Extract city from location name
      String? city;
      if (user.locationName.isNotEmpty) {
        final locationParts = user.locationName.split(',');
        if (locationParts.isNotEmpty) {
          city = locationParts[0].trim();
        }
      }

      if (kDebugMode) {
        print('Fetching air quality data for user location: ${user.locationName}');
        print('Extracted city: $city');
      }

      // Get air quality data and calculate risk
      final riskData = await _airQualityApi.getAirQualityAndCalculateRisk(
        latitude: user.latitude,
        longitude: user.longitude,
        date: DateTime.now(),
        city: city,
        locationName: user.locationName,
      );

      _riskScoreData = riskData;

      // Get the OpenAQ data
      final airQualities = await _airQualityApi.getAirQualityFromOpenAQ(
        latitude: user.latitude,
        longitude: user.longitude,
        city: city,
      );

      if (airQualities.isNotEmpty) {
        // Update the first air quality with risk score
        if (riskData.containsKey('risk_score')) {
          final riskScore = riskData['risk_score'] is String
              ? double.parse(riskData['risk_score'])
              : riskData['risk_score']?.toDouble();

          airQualities.first = airQualities.first.copyWith(
            riskScore: riskScore,
            predictionNotes: riskData['prediction_notes'],
            locationName: user.locationName,
          );
        }

        _airQualities = airQualities;

        if (kDebugMode) {
          print('Retrieved ${airQualities.length} air quality measurements');
          if (airQualities.isNotEmpty) {
            print('First measurement: ${airQualities.first.parameters?.toJson()}');
          }
        }
      } else {
        if (kDebugMode) {
          print('No air quality data found for location: ${user.locationName}');
        }
      }

      _status = AirQualityStatus.loaded;
    } catch (e) {
      _status = AirQualityStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('Error fetching OpenAQ data: $_errorMessage');
      }
    } finally {
      notifyListeners();
    }
  }
}