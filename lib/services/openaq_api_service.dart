import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:asthmaguard2/models/openaq_air_quality.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class OpenAQApiService {
  // Base URL de l'API OpenAQ
  static const String baseUrl = 'https://api.openaq.org/v2';

  // Clé API pour OpenAQ (non nécessaire pour l'API v2)
  final String? apiKey;

  // Constructeur
  OpenAQApiService({this.apiKey});

  // En-têtes HTTP pour les requêtes à l'API
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Méthode pour obtenir les données de qualité d'air pour un emplacement spécifique
  Future<OpenAQAirQuality> getAirQualityByLocation(double latitude, double longitude, {double radius = 10000.0}) async {
    try {
      if (kDebugMode) {
        print('Getting air quality for location: ($latitude, $longitude) with radius $radius');
      }

      // Construire l'URL pour la requête
      final url = '$baseUrl/locations?coordinates=$latitude,$longitude&radius=$radius&limit=1';

      if (kDebugMode) {
        print('OpenAQ locations URL: $url');
      }

      // Effectuer la requête HTTP
      final response = await http.get(Uri.parse(url), headers: _headers);

      // Vérifier si la requête a réussi
      if (response.statusCode == 200) {
        // Décoder la réponse JSON
        final Map<String, dynamic> data = json.decode(response.body);

        if (kDebugMode) {
          print('OpenAQ locations response: ${response.body}');
        }

        // Vérifier si des résultats ont été trouvés
        if (data['results'] != null && data['results'].isNotEmpty) {
          // Obtenir l'ID de l'emplacement
          final locationId = data['results'][0]['id'];
          final locationName = data['results'][0]['name'] ?? 'Unknown location';

          if (kDebugMode) {
            print('Found location: $locationName (ID: $locationId)');
          }

          // Obtenir les dernières mesures pour cet emplacement
          return await getLatestMeasurementsByLocationId(locationId, locationName, latitude, longitude);
        } else {
          if (kDebugMode) {
            print('No locations found near the specified coordinates');
          }
          throw Exception('No locations found near the specified coordinates');
        }
      } else {
        if (kDebugMode) {
          print('Failed to load locations: ${response.statusCode}');
          print('Response body: ${response.body}');
        }
        throw Exception('Failed to load locations: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting air quality by location: $e');
      rethrow;
    }
  }

  // Méthode pour obtenir les dernières mesures pour un emplacement spécifique
  Future<OpenAQAirQuality> getLatestMeasurementsByLocationId(
    dynamic locationId,
    String locationName,
    double latitude,
    double longitude
  ) async {
    try {
      if (kDebugMode) {
        print('Getting latest measurements for location ID: $locationId');
      }

      // Construire l'URL pour la requête
      final url = '$baseUrl/latest?location_id=$locationId';

      if (kDebugMode) {
        print('OpenAQ latest measurements URL: $url');
      }

      // Effectuer la requête HTTP
      final response = await http.get(Uri.parse(url), headers: _headers);

      // Vérifier si la requête a réussi
      if (response.statusCode == 200) {
        // Décoder la réponse JSON
        final Map<String, dynamic> data = json.decode(response.body);

        if (kDebugMode) {
          print('OpenAQ latest measurements response: ${response.body}');
        }

        // Ajouter des informations supplémentaires pour faciliter le traitement
        data['location_name'] = locationName;
        data['latitude'] = latitude;
        data['longitude'] = longitude;

        // Créer un objet OpenAQAirQuality à partir des données
        return OpenAQAirQuality.fromJson(data);
      } else {
        if (kDebugMode) {
          print('Failed to load measurements: ${response.statusCode}');
          print('Response body: ${response.body}');
        }
        throw Exception('Failed to load measurements: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting latest measurements: $e');
      rethrow;
    }
  }

  // Méthode pour obtenir les données de qualité d'air pour l'emplacement actuel de l'utilisateur
  Future<OpenAQAirQuality> getAirQualityForCurrentLocation() async {
    try {
      // Vérifier les permissions de localisation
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

      // Obtenir la position actuelle
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Obtenir les données de qualité d'air pour cette position
      return await getAirQualityByLocation(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('Error getting air quality for current location: $e');
      rethrow;
    }
  }

  // Méthode pour rechercher des emplacements par nom
  Future<List<Map<String, dynamic>>> searchLocationsByName(String name) async {
    try {
      // Construire l'URL pour la requête
      final url = '$baseUrl/locations?name=$name&limit=10';

      // Effectuer la requête HTTP
      final response = await http.get(Uri.parse(url), headers: _headers);

      // Vérifier si la requête a réussi
      if (response.statusCode == 200) {
        // Décoder la réponse JSON
        final Map<String, dynamic> data = json.decode(response.body);

        // Extraire les résultats
        if (data['results'] != null && data['results'] is List) {
          return List<Map<String, dynamic>>.from(data['results']);
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to search locations: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error searching locations: $e');
      rethrow;
    }
  }

  // Méthode pour obtenir les paramètres disponibles
  Future<List<Map<String, dynamic>>> getParameters() async {
    try {
      // Construire l'URL pour la requête
      final url = '$baseUrl/parameters';

      // Effectuer la requête HTTP
      final response = await http.get(Uri.parse(url), headers: _headers);

      // Vérifier si la requête a réussi
      if (response.statusCode == 200) {
        // Décoder la réponse JSON
        final Map<String, dynamic> data = json.decode(response.body);

        // Extraire les résultats
        if (data['results'] != null && data['results'] is List) {
          return List<Map<String, dynamic>>.from(data['results']);
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to get parameters: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting parameters: $e');
      rethrow;
    }
  }
}
