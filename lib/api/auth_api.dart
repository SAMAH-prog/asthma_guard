import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/models/user.dart';
import 'package:asthmaguard2/utils/constants.dart';

class AuthApi {
  final ApiClient _apiClient;

  AuthApi(this._apiClient);

  Future<Map<String, dynamic>> register({
    required String userName,
    required String email,
    required String password,
    required double latitude,
    required double longitude,
    required String locationName,
    String? asthmaSeverity,
    DateTime? dateOfBirth,
    String? passwordConfirmation,
  }) async {
    // Créer le corps de la requête dans le format attendu par le serveur
    final Map<String, dynamic> body = {
      'user_name': userName,
      'email': email,
      'password': password,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
    };

    // Ajouter la confirmation du mot de passe si elle est fournie
    if (passwordConfirmation != null) {
      body['password_confirmation'] = passwordConfirmation;
    } else {
      // Si aucune confirmation n'est fournie, utiliser le même mot de passe
      body['password_confirmation'] = password;
    }

    if (asthmaSeverity != null) {
      body['asthma_severity'] = asthmaSeverity;
    }

    if (dateOfBirth != null) {
      body['date_of_birth'] = dateOfBirth.toIso8601String().split('T')[0];
    }

    final response = await _apiClient.post(
      AppConstants.registerEndpoint,
      body: body,
      requiresAuth: false,
    );

    if (response['token'] != null) {
      await _apiClient.saveToken(response['token']);
    }

    return response;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // Créer le corps de la requête dans le format attendu par le serveur
    final Map<String, dynamic> body = {
      'email': email,
      'password': password,
    };

    final response = await _apiClient.post(
      AppConstants.loginEndpoint,
      body: body,
      requiresAuth: false,
    );

    if (response['token'] != null) {
      await _apiClient.saveToken(response['token']);
    }

    return response;
  }

  Future<void> logout() async {
    try {
      // Envoyer une requête POST à l'endpoint de déconnexion
      // avec les en-têtes Content-Type et Accept définis sur application/json
      await _apiClient.post(
        AppConstants.logoutEndpoint,
        requiresAuth: true, // Nécessite un token d'authentification valide
      );
    } finally {
      // Supprimer le token d'authentification, même en cas d'erreur
      await _apiClient.deleteToken();
    }
  }

  Future<String?> getToken() async {
    return await _apiClient.getToken();
  }

  Future<User> getProfile() async {
    try {
      final response = await _apiClient.get(AppConstants.profileEndpoint);

      // Afficher la réponse pour le débogage
      if (kDebugMode) {
        print('GET PROFILE RESPONSE: $response');
      }

      // Vérifier si la réponse contient directement les données utilisateur ou si elles sont dans un objet 'user'
      final userData = response is Map<String, dynamic> && response.containsKey('user')
          ? response['user']
          : response;

      return User.fromJson(userData);
    } catch (e) {
      if (kDebugMode) {
        print('GET PROFILE ERROR: $e');
      }
      rethrow;
    }
  }

  Future<User> updateProfile({
    String? userName,
    String? email,
    double? latitude,
    double? longitude,
    String? locationName,
    String? asthmaSeverity,
    DateTime? dateOfBirth,
  }) async {
    // Créer le corps de la requête dans le format attendu par le serveur
    final Map<String, dynamic> body = {};

    if (userName != null) body['user_name'] = userName;
    if (email != null) body['email'] = email;
    if (latitude != null) body['latitude'] = latitude;
    if (longitude != null) body['longitude'] = longitude;
    if (locationName != null) body['location_name'] = locationName;
    if (asthmaSeverity != null) body['asthma_severity'] = asthmaSeverity;
    if (dateOfBirth != null) {
      body['date_of_birth'] = dateOfBirth.toIso8601String().split('T')[0];
    }

    final response = await _apiClient.put(
      AppConstants.profileEndpoint,
      body: body,
    );

    return User.fromJson(response['user']);
  }
}
