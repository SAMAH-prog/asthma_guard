import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:asthmaguard2/utils/constants.dart';

class ApiClient {
  final String baseUrl;
  final http.Client _httpClient;
  final FlutterSecureStorage _secureStorage;

  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    FlutterSecureStorage? secureStorage,
  }) : _httpClient = httpClient ?? http.Client(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<String?> getToken() async {
    final token = await _secureStorage.read(key: AppConstants.tokenKey);
    // Mettre à jour la variable statique
    AppConstants.authToken = token;
    return token;
  }

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: AppConstants.tokenKey, value: token);
    // Mettre à jour la variable statique pour un accès facile
    AppConstants.authToken = token;
  }

  Future<void> deleteToken() async {
    await _secureStorage.delete(key: AppConstants.tokenKey);
    // Effacer la variable statique
    AppConstants.authToken = null;
  }

  Future<Map<String, String>> _getHeaders({bool requiresAuth = true}) async {
    // Définir les en-têtes de base pour toutes les requêtes
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Ajouter le token d'authentification si nécessaire
    if (requiresAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<dynamic> get(String endpoint, {dynamic body, bool requiresAuth = true}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);

      // Afficher les données envoyées pour le débogage
      if (kDebugMode) {
        print('API REQUEST URL: $baseUrl$endpoint');
        print('API REQUEST HEADERS: $headers');
        if (body != null) {
          print('API REQUEST BODY: ${json.encode(body)}');
        }
      }

      // Si un corps est fourni, utiliser une requête POST avec la méthode GET simulée
      // car HTTP GET ne supporte pas de corps dans la requête standard
      http.Response response;

      if (body != null) {
        // Pour les API qui attendent un corps JSON avec une méthode GET,
        // nous avons plusieurs options:

        // Option 1: Ajouter les paramètres à l'URL pour une requête GET
        if (body is Map && body.containsKey('date')) {
          // Cas spécial pour les requêtes avec date - utiliser des paramètres de requête
          final String dateParam = Uri.encodeComponent(body['date']);
          final Uri uriWithParams = Uri.parse('$baseUrl$endpoint?date=$dateParam');

          if (kDebugMode) {
            print('Using GET with query parameters: $uriWithParams');
          }

          try {
            response = await _httpClient.get(
              uriWithParams,
              headers: headers,
            );
          } catch (e) {
            if (kDebugMode) {
              print('Error with GET request using query parameters: $e');
              print('Falling back to POST with X-HTTP-Method-Override');
            }

            // Fallback to POST with X-HTTP-Method-Override
            final Map<String, String> headersWithOverride = Map.from(headers);
            headersWithOverride['X-HTTP-Method-Override'] = 'GET';

            final Uri uri = Uri.parse('$baseUrl$endpoint');
            response = await _httpClient.post(
              uri,
              headers: headersWithOverride,
              body: json.encode(body),
            );
          }
        } else {
          // Option 2: Utiliser POST avec X-HTTP-Method-Override
          final Map<String, String> headersWithOverride = Map.from(headers);
          headersWithOverride['X-HTTP-Method-Override'] = 'GET';

          if (kDebugMode) {
            print('Using POST with X-HTTP-Method-Override: GET for endpoint with body');
            print('Request body: ${json.encode(body)}');
          }

          final Uri uri = Uri.parse('$baseUrl$endpoint');
          response = await _httpClient.post(
            uri,
            headers: headersWithOverride,
            body: json.encode(body),
          );
        }
      } else {
        // Requête GET standard sans corps
        final Uri uri = Uri.parse('$baseUrl$endpoint');
        response = await _httpClient.get(
          uri,
          headers: headers,
        );
      }

      // Afficher la réponse pour le débogage
      if (kDebugMode) {
        print('API RESPONSE STATUS: ${response.statusCode}');
        print('API RESPONSE BODY: ${response.body}');
      }

      return _processResponse(response);
    } catch (e) {
      if (kDebugMode) {
        print('API ERROR: $e');
      }
      throw _handleError(e);
    }
  }

  Future<dynamic> post(String endpoint, {dynamic body, bool requiresAuth = true}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);

      // Afficher les données envoyées pour le débogage
      if (kDebugMode) {
        print('API REQUEST URL: $baseUrl$endpoint');
        print('API REQUEST HEADERS: $headers');
        print('API REQUEST BODY: ${body != null ? json.encode(body) : null}');
      }

      // Pour l'endpoint de déconnexion, s'assurer que les en-têtes sont correctement définis
      // même si le corps est null
      final response = await _httpClient.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );

      // Afficher la réponse pour le débogage
      if (kDebugMode) {
        print('API RESPONSE STATUS: ${response.statusCode}');
        print('API RESPONSE BODY: ${response.body}');
      }

      return _processResponse(response);
    } catch (e) {
      if (kDebugMode) {
        print('API ERROR: $e');
      }
      throw _handleError(e);
    }
  }

  Future<dynamic> put(String endpoint, {dynamic body, bool requiresAuth = true}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      final response = await _httpClient.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );

      return _processResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<dynamic> patch(String endpoint, {dynamic body, bool requiresAuth = true}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);

      // Afficher les données envoyées pour le débogage
      if (kDebugMode) {
        print('API REQUEST URL: $baseUrl$endpoint');
        print('API REQUEST METHOD: PATCH');
        print('API REQUEST HEADERS: $headers');
        print('API REQUEST BODY: ${body != null ? json.encode(body) : null}');
      }

      final response = await _httpClient.patch(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );

      // Afficher la réponse pour le débogage
      if (kDebugMode) {
        print('API RESPONSE STATUS: ${response.statusCode}');
        print('API RESPONSE BODY: ${response.body}');
      }

      return _processResponse(response);
    } catch (e) {
      if (kDebugMode) {
        print('API ERROR: $e');
      }
      throw _handleError(e);
    }
  }

  Future<dynamic> delete(String endpoint, {bool requiresAuth = true}) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);

      // Afficher les données envoyées pour le débogage
      if (kDebugMode) {
        print('API REQUEST URL: $baseUrl$endpoint');
        print('API REQUEST METHOD: DELETE');
        print('API REQUEST HEADERS: $headers');
      }

      final response = await _httpClient.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );

      // Afficher la réponse pour le débogage
      if (kDebugMode) {
        print('API RESPONSE STATUS: ${response.statusCode}');
        print('API RESPONSE BODY: ${response.body}');
      }

      return _processResponse(response);
    } catch (e) {
      if (kDebugMode) {
        print('API ERROR: $e');
      }
      throw _handleError(e);
    }
  }

  dynamic _processResponse(http.Response response) {
    if (kDebugMode) {
      print('Processing response with status code: ${response.statusCode}');
      print('Response body: ${response.body}');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;

      try {
        return json.decode(response.body);
      } catch (e) {
        if (kDebugMode) {
          print('Error decoding JSON response: $e');
          print('Response body: ${response.body}');
        }
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Error decoding response: $e',
        );
      }
    } else {
      Map<String, dynamic> errorBody;

      try {
        errorBody = response.body.isNotEmpty
            ? json.decode(response.body)
            : {'message': 'Unknown error occurred'};
      } catch (e) {
        if (kDebugMode) {
          print('Error decoding error response: $e');
          print('Response body: ${response.body}');
        }
        errorBody = {
          'message': 'Error decoding error response: ${response.body}',
        };
      }

      final String errorMessage = errorBody['message'] ??
                                 (errorBody['error'] is String ? errorBody['error'] : null) ??
                                 'Unknown error occurred (Status: ${response.statusCode})';

      throw ApiException(
        statusCode: response.statusCode,
        message: errorMessage,
        errors: errorBody['errors'],
      );
    }
  }

  Exception _handleError(dynamic error) {
    if (kDebugMode) {
      print('API Error: $error');
    }

    if (error is ApiException) {
      return error;
    }

    return ApiException(
      statusCode: 0,
      message: error.toString(),
    );
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic errors;

  ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  @override
  String toString() {
    return 'ApiException: [$statusCode] $message';
  }
}
