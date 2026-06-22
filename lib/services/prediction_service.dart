import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:asthmaguard2/models/predict_request.dart';
import 'package:asthmaguard2/utils/constants.dart';

class PredictionService {
  static final PredictionService _instance = PredictionService._internal();
  factory PredictionService() => _instance;
  PredictionService._internal();

  /// Envoie une requête à l'API pour obtenir une prédiction d'asthme
  Future<PredictResponse> predictAsthmaSymptoms(PredictRequest request) async {
    try {
      final url = Uri.parse('${AppConstants.baseUrl}${AppConstants.predictEndpoint}');

      // Utiliser le token d'authentification stocké dans AppConstants
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      // Ajouter le token d'authentification s'il est disponible
      if (AppConstants.authToken != null) {
        headers['Authorization'] = 'Bearer ${AppConstants.authToken}';
      }

      debugPrint('Sending prediction request to: $url');
      debugPrint('Request body: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          // Nettoyer la réponse si nécessaire
          String responseBody = response.body;
          if (responseBody.contains('"predicted_sympt') && responseBody.contains('ghtness}om"')) {
            debugPrint('Malformed response detected, attempting to fix');
            responseBody = responseBody.replaceAll('"predicted_sympt                 ghtness}om"', '"predicted_symptom":"chest_tightness"');
            debugPrint('Fixed response: $responseBody');
          }

          final jsonResponse = jsonDecode(responseBody);
          debugPrint('Decoded JSON response: $jsonResponse');

          // Vérifier si la réponse contient une erreur
          if (jsonResponse is Map<String, dynamic> && jsonResponse.containsKey('error')) {
            debugPrint('Error in server response: ${jsonResponse['error']}');
            throw Exception('Server error: ${jsonResponse['error']}');
          }

          // Vérifier si les champs attendus sont présents
          if (jsonResponse is Map<String, dynamic>) {
            // Afficher les champs pour le débogage
            debugPrint('Response fields: ${jsonResponse.keys.join(', ')}');

            // Vérifier les champs spécifiques
            if (jsonResponse.containsKey('probability_percentage')) {
              debugPrint('probability_percentage: ${jsonResponse['probability_percentage']}');
            } else {
              debugPrint('Warning: probability_percentage field missing');
            }

            if (jsonResponse.containsKey('risk_level')) {
              debugPrint('risk_level: ${jsonResponse['risk_level']}');
            } else {
              debugPrint('Warning: risk_level field missing');
            }

            if (jsonResponse.containsKey('predicted_symptom')) {
              debugPrint('predicted_symptom: ${jsonResponse['predicted_symptom']}');
            } else {
              debugPrint('Warning: predicted_symptom field missing');
            }
          }

          return PredictResponse.fromJson(jsonResponse);
        } catch (parseError) {
          debugPrint('Error parsing JSON response: $parseError');
          // Si la réponse n'est pas au format attendu, lancer une exception
          throw Exception('Failed to parse prediction response: $parseError');
        }
      } else {
        // Essayer de décoder le message d'erreur
        String errorMessage;
        try {
          final errorJson = jsonDecode(response.body);
          errorMessage = errorJson['message'] ?? 'Unknown error';
        } catch (e) {
          errorMessage = response.body;
        }

        debugPrint('Error predicting asthma symptoms: ${response.statusCode} - $errorMessage');
        throw Exception('Failed to predict asthma symptoms: $errorMessage');
      }
    } catch (e) {
      debugPrint('Exception predicting asthma symptoms: $e');
      throw Exception('Failed to predict asthma symptoms: $e');
    }
  }


}
