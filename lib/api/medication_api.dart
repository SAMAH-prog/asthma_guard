import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/models/medication.dart';
import 'package:asthmaguard2/utils/constants.dart';

class MedicationApi {
  final ApiClient _apiClient;

  MedicationApi(this._apiClient);

  Future<List<Medication>> getMedications() async {
    // Afficher les données envoyées pour le débogage
    if (kDebugMode) {
      print('GETTING MEDICATIONS');
    }

    final response = await _apiClient.get(AppConstants.medicationsEndpoint);

    if (kDebugMode) {
      print('MEDICATIONS RESPONSE: $response');
    }

    if (response is List) {
      // Si la réponse est directement une liste
      return response.map((item) => Medication.fromJson(item)).toList();
    } else if (response is Map) {
      // Vérifier les différentes structures de réponse possibles
      if (response['data'] is List) {
        // Structure: { "data": [...] }
        return (response['data'] as List).map((item) => Medication.fromJson(item)).toList();
      } else if (response['medications'] is List) {
        // Structure: { "message": "...", "medications": [...] }
        return (response['medications'] as List).map((item) => Medication.fromJson(item)).toList();
      } else if (response.containsKey('message') && response.containsKey('medication')) {
        // Structure: { "message": "...", "medication": {...} }
        // Un seul médicament
        return [Medication.fromJson(response['medication'])];
      }
    }

    // Si aucune structure reconnue, retourner une liste vide
    if (kDebugMode) {
      print('WARNING: Unrecognized response format for medications: $response');
    }
    return [];
  }

  Future<Medication> addMedication({
    required String name,
    required String dosage,
    required String frequency,
    required String type,
  }) async {
    // Vérifier que le type est valide
    if (!AppConstants.medicationTypes.contains(type)) {
      throw Exception('Invalid medication type. Must be one of: ${AppConstants.medicationTypes.join(', ')}');
    }

    // Créer le corps de la requête dans le format attendu par le serveur
    final Map<String, dynamic> body = {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'type': type,
    };

    // Envoyer la requête POST avec les en-têtes Content-Type et Accept définis sur application/json
    final response = await _apiClient.post(
      AppConstants.medicationsEndpoint,
      body: body,
      requiresAuth: true, // Nécessite un token d'authentification valide
    );

    // Analyser la réponse et retourner un objet Medication
    // La réponse peut contenir l'objet médicament directement ou dans un champ 'medication'
    if (response is Map<String, dynamic>) {
      if (response.containsKey('medication')) {
        // Si la réponse contient un champ 'medication', l'utiliser
        return Medication.fromJson(response['medication']);
      } else {
        // Sinon, utiliser la réponse directement
        return Medication.fromJson(response);
      }
    } else {
      // Si la réponse n'est pas un Map, lancer une exception
      throw Exception('Invalid response format: $response');
    }
  }

  Future<Medication> updateMedication({
    required String id,
    String? name,
    String? dosage,
    String? frequency,
    String? type,
  }) async {
    // Vérifier que le type est valide s'il est fourni
    if (type != null && !AppConstants.medicationTypes.contains(type)) {
      throw Exception('Invalid medication type. Must be one of: ${AppConstants.medicationTypes.join(', ')}');
    }

    // Créer le corps de la requête avec seulement les champs fournis
    final Map<String, dynamic> body = {};

    if (name != null) {
      if (name.isEmpty || name.length > 255) {
        throw Exception('Medication name must not be empty and must not exceed 255 characters');
      }
      body['name'] = name;
    }

    if (dosage != null) {
      if (dosage.isEmpty || dosage.length > 100) {
        throw Exception('Dosage must not be empty and must not exceed 100 characters');
      }
      body['dosage'] = dosage;
    }

    if (frequency != null) {
      if (frequency.isEmpty || frequency.length > 100) {
        throw Exception('Frequency must not be empty and must not exceed 100 characters');
      }
      body['frequency'] = frequency;
    }

    if (type != null) {
      body['type'] = type;
    }

    // Afficher les données envoyées pour le débogage
    if (kDebugMode) {
      print('UPDATING MEDICATION: id=$id, body=$body');
    }

    // Envoyer la requête PATCH avec les en-têtes Content-Type et Accept définis sur application/json
    final response = await _apiClient.patch(
      '${AppConstants.medicationsEndpoint}/$id',
      body: body,
      requiresAuth: true, // Nécessite un token d'authentification valide
    );

    // Analyser la réponse et retourner un objet Medication
    if (response is Map<String, dynamic>) {
      if (response.containsKey('medication')) {
        // Si la réponse contient un champ 'medication', l'utiliser
        return Medication.fromJson(response['medication']);
      } else {
        // Sinon, utiliser la réponse directement
        return Medication.fromJson(response);
      }
    } else {
      // Si la réponse n'est pas un Map, lancer une exception
      throw Exception('Invalid response format: $response');
    }
  }

  Future<Map<String, dynamic>> deleteMedication(String id) async {
    // Afficher les données envoyées pour le débogage
    if (kDebugMode) {
      print('DELETING MEDICATION: id=$id');
    }

    // Envoyer la requête DELETE avec les en-têtes Content-Type et Accept définis sur application/json
    final response = await _apiClient.delete(
      '${AppConstants.medicationsEndpoint}/$id',
      requiresAuth: true, // Nécessite un token d'authentification valide
    );

    // Retourner la réponse pour permettre au provider de vérifier le succès
    if (response is Map<String, dynamic>) {
      return response;
    } else if (response == null) {
      // Si la réponse est null, considérer que la suppression a réussi
      return {'message': 'Medication deactivated successfully'};
    } else {
      // Si la réponse n'est pas un Map, lancer une exception
      throw Exception('Invalid response format: $response');
    }
  }
}
