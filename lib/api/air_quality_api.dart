import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:asthmaguard2/models/air_quality.dart';
import 'package:asthmaguard2/models/parameter.dart';
import 'package:asthmaguard2/utils/constants.dart';

class AirQualityApi {
  final dynamic apiClient;

  AirQualityApi(this.apiClient);

  Future<Map<String, dynamic>> getAirQuality({
    required double latitude,
    required double longitude,
    DateTime? date,
  }) async {
    try {
      final response = await apiClient.get(
        AppConstants.airQualitiesEndpoint,
        body: {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'date': date != null 
              ? date.toIso8601String().split('T')[0] 
              : DateTime.now().toIso8601String().split('T')[0],
        },
      );

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting air quality data: $e');
      }
      throw Exception('Error getting air quality data: $e');
    }
  }

  Future<List<AirQuality>> getAirQualitiesByDay({
    required DateTime date,
    required double latitude,
    required double longitude,
    int radius = 10000,
    int limit = 100,
  }) async {
    if (kDebugMode) {
      print('Getting air qualities for date: ${date.toIso8601String()} at ($latitude, $longitude)');
    }

    try {
      final response = await apiClient.get(
        AppConstants.airQualitiesByDayEndpoint,
        body: {
          'date': date.toIso8601String().split('T')[0],
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'radius': radius.toString(),
          'limit': limit.toString(),
        },
      );

      if (kDebugMode) {
        print('Air qualities response: $response');
      }

      if (response is Map<String, dynamic>) {
        if (response.containsKey('air_qualities') && response['air_qualities'] is List) {
          final airQualities = response['air_qualities'] as List<dynamic>;

          if (kDebugMode) {
            print('Found ${airQualities.length} air qualities');
          }

          return airQualities.map((item) => AirQuality.fromJson(item)).toList();
        } else if (response.containsKey('results') && response['results'] is List) {
          final measurements = response['results'] as List<dynamic>;

          if (kDebugMode) {
            print('Found ${measurements.length} measurements');
          }

          return measurements.map((item) {
            final mapItem = item as Map<String, dynamic>;
            return AirQuality.fromJson({
              'date': mapItem['date']['utc'],
              'latitude': mapItem['coordinates']['latitude'],
              'longitude': mapItem['coordinates']['longitude'],
              'parameter': mapItem['parameter'],
              'value': mapItem['value'],
              'unit': mapItem['unit'],
              'source': 'API',
            });
          }).toList();
        }
      }

      if (kDebugMode) {
        print('No air quality data found or unrecognized response format');
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getting air qualities: $e');
      }
      throw Exception('Failed to load air quality data: $e');
    }
  }

  Future<Map<String, dynamic>> calculateRiskScore({
    required DateTime date,
    required Map<String, dynamic> airQualityData,
  }) async {
    try {
      final response = await apiClient.post(
        AppConstants.riskScoreEndpoint,
        body: {
          'date': date.toIso8601String().split('T')[0],
          'air_quality': airQualityData,
        },
      );

      if (kDebugMode) {
        print('Risk score response: $response');
      }

      if (response is Map<String, dynamic>) {
        return response;
      } else {
        throw Exception('Invalid risk score response format');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error calculating risk score: $e');
      }
      rethrow;
    }
  }

  Future<List<AirQuality>> getAirQualityFromOpenAQByCity({
    required String city,
    int limit = 10,
  }) async {
    if (kDebugMode) {
      print('Fetching OpenAQ data for city: $city');
    }

    try {
      final encodedCity = Uri.encodeComponent(city);
      final url = Uri.parse(
        'https://api.openaq.org/v2/locations?city=$encodedCity&limit=$limit',
      );

      if (kDebugMode) {
        print('OpenAQ URL for city search: $url');
      }

      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (kDebugMode) {
          print('OpenAQ city search response: ${response.body}');
        }

        if (data is Map<String, dynamic> && data.containsKey('results')) {
          final locations = data['results'] as List<dynamic>;

          if (kDebugMode) {
            print('Found ${locations.length} OpenAQ locations for city: $city');
          }

          if (locations.isEmpty) {
            if (kDebugMode) {
              print('No locations found for city: $city');
            }
            return [];
          }

          List<AirQuality> airQualities = [];

          for (var location in locations) {
            final locationData = location as Map<String, dynamic>;

            if (!locationData.containsKey('id') || locationData['id'] == null) {
              if (kDebugMode) {
                print('Skipping location with missing ID');
              }
              continue;
            }

            final locationId = locationData['id'];
            final locationName = locationData['name'] ?? city;
            final latitude = locationData['coordinates']?['latitude'] ?? 0.0;
            final longitude = locationData['coordinates']?['longitude'] ?? 0.0;

            if (kDebugMode) {
              print('Getting measurements for location: $locationName (ID: $locationId)');
            }

            try {
              final measurementsUrl = Uri.parse(
                'https://api.openaq.org/v2/latest?location_id=$locationId',
              );

              final measurementsResponse = await http.get(
                measurementsUrl,
                headers: {'Accept': 'application/json'},
              );

              if (measurementsResponse.statusCode == 200) {
                final measurementsData = jsonDecode(measurementsResponse.body);

                if (kDebugMode) {
                  print('Measurements response: ${measurementsResponse.body}');
                }

                if (measurementsData is Map<String, dynamic> &&
                    measurementsData.containsKey('results')) {
                  final locationResults = measurementsData['results'] as List<dynamic>;

                  for (var locationResult in locationResults) {
                    final locationResultData = locationResult as Map<String, dynamic>;

                    if (locationResultData.containsKey('measurements') &&
                        locationResultData['measurements'] is List &&
                        locationResultData['measurements'].isNotEmpty) {
                      final measurements = locationResultData['measurements'] as List<dynamic>;
                      final Map<String, dynamic> parameterValues = {};

                      for (var measurement in measurements) {
                        final measurementData = measurement as Map<String, dynamic>;
                        final parameter = measurementData['parameter']?.toString();
                        final value = measurementData['value'];
                        final unit = measurementData['unit']?.toString();

                        if (parameter != null && value != null && unit != null) {
                          parameterValues[parameter] = {
                            'value': value,
                            'unit': unit,
                          };
                        }
                      }

                      if (parameterValues.isNotEmpty) {
                        final airQuality = AirQuality(
                          date: DateTime.now(),
                          latitude: latitude,
                          longitude: longitude,
                          locationName: locationName,
                          source: 'OpenAQ',
                          parameters: Parameter.fromJson(parameterValues),
                        );

                        airQualities.add(airQuality);

                        if (kDebugMode) {
                          print('Added air quality for location: $locationName with ${parameterValues.length} parameters');
                        }
                      }
                    }
                  }
                }
              }
            } catch (e) {
              if (kDebugMode) {
                print('Error getting measurements for location $locationId: $e');
              }
            }
          }

          if (kDebugMode) {
            print('Processed ${airQualities.length} air quality measurements for city: $city');
          }

          return airQualities;
        }
      }

      if (kDebugMode) {
        print('No OpenAQ data available for city: $city or invalid response (Status: ${response.statusCode})');
        print('Response body: ${response.body}');
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching OpenAQ data by city: $e');
      }
      throw Exception('Failed to load OpenAQ data for city: $city - $e');
    }
  }

  Future<List<AirQuality>> getAirQualityFromOpenAQ({
    required double latitude,
    required double longitude,
    String? city,
    int radius = 10000,
    int limit = 10,
  }) async {
    if (city != null && city.isNotEmpty) {
      try {
        final cityResults = await getAirQualityFromOpenAQByCity(city: city, limit: limit);
        if (cityResults.isNotEmpty) {
          if (kDebugMode) {
            print('Successfully retrieved air quality data for city: $city');
          }
          return cityResults;
        }
      } catch (e) {
        if (kDebugMode) {
          print('Failed to get air quality by city, falling back to coordinates: $e');
        }
      }
    }

    if (kDebugMode) {
      print('Fetching OpenAQ data at coordinates ($latitude, $longitude)');
    }

    try {
      final url = Uri.parse(
        'https://api.openaq.org/v2/locations?coordinates=$latitude,$longitude&radius=$radius&limit=$limit',
      );

      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (kDebugMode) {
          print('OpenAQ coordinates search response: ${response.body}');
        }

        if (data is Map<String, dynamic> && data.containsKey('results')) {
          final locations = data['results'] as List<dynamic>;

          if (locations.isEmpty) {
            if (kDebugMode) {
              print('No locations found near coordinates ($latitude, $longitude)');
            }
            return [];
          }

          List<AirQuality> airQualities = [];

          for (var location in locations) {
            final locationData = location as Map<String, dynamic>;

            if (!locationData.containsKey('id') || locationData['id'] == null) {
              if (kDebugMode) {
                print('Skipping location with missing ID');
              }
              continue;
            }

            final locationId = locationData['id'];
            final locationName = locationData['name'] ?? 'Unknown location';
            final locationLatitude = locationData['coordinates']?['latitude'] ?? latitude;
            final locationLongitude = locationData['coordinates']?['longitude'] ?? longitude;

            if (kDebugMode) {
              print('Getting measurements for location: $locationName (ID: $locationId)');
            }

            try {
              final measurementsUrl = Uri.parse(
                'https://api.openaq.org/v2/latest?location_id=$locationId',
              );

              final measurementsResponse = await http.get(
                measurementsUrl,
                headers: {'Accept': 'application/json'},
              );

              if (measurementsResponse.statusCode == 200) {
                final measurementsData = jsonDecode(measurementsResponse.body);

                if (kDebugMode) {
                  print('Measurements response for location $locationId: ${measurementsResponse.body}');
                }

                if (measurementsData is Map<String, dynamic> &&
                    measurementsData.containsKey('results')) {
                  final locationResults = measurementsData['results'] as List<dynamic>;

                  for (var locationResult in locationResults) {
                    final locationResultData = locationResult as Map<String, dynamic>;

                    if (locationResultData.containsKey('measurements') &&
                        locationResultData['measurements'] is List &&
                        locationResultData['measurements'].isNotEmpty) {
                      final measurements = locationResultData['measurements'] as List<dynamic>;
                      final Map<String, dynamic> parameterValues = {};

                      for (var measurement in measurements) {
                        final measurementData = measurement as Map<String, dynamic>;
                        final parameter = measurementData['parameter']?.toString();
                        final value = measurementData['value'];
                        final unit = measurementData['unit']?.toString();

                        if (parameter != null && value != null && unit != null) {
                          parameterValues[parameter] = {
                            'value': value,
                            'unit': unit,
                          };
                        }
                      }

                      if (parameterValues.isNotEmpty) {
                        final airQuality = AirQuality(
                          date: DateTime.now(),
                          latitude: locationLatitude,
                          longitude: locationLongitude,
                          locationName: locationName,
                          source: 'OpenAQ',
                          parameters: Parameter.fromJson(parameterValues),
                        );

                        airQualities.add(airQuality);

                        if (kDebugMode) {
                          print('Added air quality for location: $locationName with ${parameterValues.length} parameters');
                        }
                      }
                    }
                  }
                }
              } else {
                if (kDebugMode) {
                  print('Failed to fetch measurements for location $locationId: ${measurementsResponse.statusCode}');
                }
              }
            } catch (e) {
              if (kDebugMode) {
                print('Error getting measurements for location $locationId: $e');
              }
            }
          }

          if (kDebugMode) {
            print('Processed ${airQualities.length} air quality measurements for coordinates');
          }

          return airQualities;
        } else {
          if (kDebugMode) {
            print('Invalid OpenAQ response format: ${response.body}');
          }
          return [];
        }
      } else {
        if (kDebugMode) {
          print('OpenAQ API error: ${response.statusCode} - ${response.body}');
        }
        return [];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching OpenAQ data by coordinates: $e');
      }
      throw Exception('Failed to load OpenAQ data: $e');
    }
  }

  Future<Map<String, dynamic>> getAirQualityAndCalculateRisk({
    required double latitude,
    required double longitude,
    required DateTime date,
    String? city,
    String? locationName,
  }) async {
    try {
      final airQualities = await getAirQualityFromOpenAQ(
        latitude: latitude,
        longitude: longitude,
        city: city,
      );

      if (airQualities.isEmpty) {
        throw Exception('No air quality data available');
      }

      final Map<String, dynamic> parameters = {};

      for (var aq in airQualities) {
        if (aq.parameters != null && aq.parameters!.toJson().isNotEmpty) {
          parameters.addAll(aq.parameters!.toCreateJson());
        }
      }

      final airQualityData = {
        'latitude': latitude,
        'longitude': longitude,
        'location_name': locationName ?? city ?? 'User Location',
        'source': 'OpenAQ',
        'parameters': parameters,
      };

      if (kDebugMode) {
        print('Calculating risk score for location: ${airQualityData['location_name']}');
      }

      return await calculateRiskScore(
        date: date,
        airQualityData: airQualityData,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting air quality and calculating risk: $e');
      }
      rethrow;
    }
  }
}