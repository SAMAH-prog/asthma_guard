import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/models/traitement.dart';
import 'package:asthmaguard2/utils/constants.dart';

class TraitementApi {
  final ApiClient _apiClient;

  TraitementApi(this._apiClient);

  Future<List<Traitement>> getTraitements() async {
    if (kDebugMode) {
      print('GETTING TRAITEMENTS');
    }

    final response = await _apiClient.get(AppConstants.traitementsEndpoint);

    if (kDebugMode) {
      print('TRAITEMENTS RESPONSE: $response');
    }

    if (response is List) {
      return response.map((item) => Traitement.fromJson(item)).toList();
    } else if (response is Map) {
      if (response['data'] is List) {
        return (response['data'] as List)
            .map((item) => Traitement.fromJson(item))
            .toList();
      } else if (response['traitements'] is List) {
        return (response['traitements'] as List)
            .map((item) => Traitement.fromJson(item))
            .toList();
      } else if (response.containsKey('message') &&
          response.containsKey('traitement')) {
        return [Traitement.fromJson(response['traitement'])];
      } else if (response['medications'] is List) {
        return (response['medications'] as List)
            .map((item) => Traitement.fromJson(item))
            .toList();
      } else if (response.containsKey('medication')) {
        return [Traitement.fromJson(response['medication'])];
      }
    }

    if (kDebugMode) {
      print('WARNING: Unrecognized response format for traitements: $response');
    }
    return [];
  }

  Future<Traitement> addTraitement({
    required String nom,
    required String dosage,
    required String posologie,
    required String frequence,
    required DateTime dateDebut,
    required int duree,
    int? stockRestant,
    bool isActif = true,
    String? notes,
  }) async {
    final Map<String, dynamic> body = {
      'name': nom,
      'nom': nom,
      'dosage': dosage,
      'frequency': posologie,
      'frequence': frequence,
      'date_debut': dateDebut.toIso8601String(),
      'duree': duree,
      'is_actif': isActif ? 1 : 0,
      'is_active': isActif ? 1 : 0,
      'active': isActif ? 1 : 0,
      'notes': notes ?? '',
      // TEMPORARY FIX (2024-06-13): The backend still has a required
      // validation rule on 'type'. The 'type' field has been intentionally
      // removed from the frontend Traitement model. A dummy value is passed
      // here to prevent 422 errors while the backend is updated.
      // TODO: Remove this line once the backend removes the 'type' requirement.
      'type': 'generic',
    };
    if (stockRestant != null) {
      body['stock_restant'] = stockRestant;
    }

    final response = await _apiClient.post(
      AppConstants.traitementsEndpoint,
      body: body,
      requiresAuth: true,
    );

    if (kDebugMode) {
      print('ADD TRAITEMENT RESPONSE: $response');
    }

    if (response is Map<String, dynamic>) {
      Traitement parsed;
      if (response.containsKey('traitement')) {
        parsed = Traitement.fromJson(response['traitement']);
      } else if (response.containsKey('medication')) {
        parsed = Traitement.fromJson(response['medication']);
      } else {
        parsed = Traitement.fromJson(response);
      }
      // The server may not echo is_actif reliably after a POST.
      // Always stamp the value we intentionally sent so the in-memory
      // object is authoritative regardless of what the backend returns.
      return parsed.copyWith(isActif: isActif);
    }

    throw Exception('Invalid response format: $response');
  }

  Future<Traitement> updateTraitement({
    required String id,
    String? nom,
    String? dosage,
    String? posologie,
    String? frequence,
    DateTime? dateDebut,
    int? duree,
    int? stockRestant,
    bool? isActif,
    String? notes,
  }) async {
    final Map<String, dynamic> body = {
      // TEMPORARY FIX (2024-06-13): Same as addTraitement — backend still
      // requires 'type'. Remove once backend validation is relaxed.
      // TODO: Remove this line once the backend removes the 'type' requirement.
      'type': 'generic',
    };

    if (nom != null) {
      if (nom.isEmpty || nom.length > 255) {
        throw Exception(
            'Traitement name must not be empty and must not exceed 255 characters');
      }
      body['nom'] = nom;
    }
    if (dosage != null) {
      if (dosage.isEmpty || dosage.length > 100) {
        throw Exception(
            'Dosage must not be empty and must not exceed 100 characters');
      }
      body['dosage'] = dosage;
    }
    if (posologie != null) {
      if (posologie.isEmpty || posologie.length > 100) {
        throw Exception(
            'Posologie must not be empty and must not exceed 100 characters');
      }
      body['frequency'] = posologie;
    }
    if (frequence != null) {
      if (frequence.isEmpty || frequence.length > 100) {
        throw Exception(
            'Fréquence must not be empty and must not exceed 100 characters');
      }
      body['frequence'] = frequence;
    }
    if (dateDebut != null) {
      body['date_debut'] = dateDebut.toIso8601String();
    }
    if (duree != null) {
      body['duree'] = duree;
    }
    if (stockRestant != null) {
      body['stock_restant'] = stockRestant;
    }
    if (isActif != null) {
      body['is_actif'] = isActif ? 1 : 0;
      body['is_active'] = isActif ? 1 : 0;
      body['active'] = isActif ? 1 : 0;
    }
    if (notes != null) {
      body['notes'] = notes;
    } else {
      body['notes'] = '';
    }

    if (kDebugMode) {
      print('UPDATING TRAITEMENT: id=$id, body=$body');
    }

    final response = await _apiClient.patch(
      '${AppConstants.traitementsEndpoint}/$id',
      body: body,
      requiresAuth: true,
    );

    if (kDebugMode) {
      print('UPDATE TRAITEMENT RESPONSE: $response');
    }

    if (response is Map<String, dynamic>) {
      Traitement parsed;
      if (response.containsKey('traitement')) {
        parsed = Traitement.fromJson(response['traitement']);
      } else if (response.containsKey('medication')) {
        parsed = Traitement.fromJson(response['medication']);
      } else {
        parsed = Traitement.fromJson(response);
      }
      // The server does not reliably echo is_actif back in the PATCH response.
      // Always stamp the value we intentionally sent so the in-memory object
      // stays authoritative and the list UI reflects exactly what was saved.
      if (isActif != null) {
        return parsed.copyWith(isActif: isActif);
      }
      return parsed;
    }

    throw Exception('Invalid response format: $response');
  }

  Future<Map<String, dynamic>> deleteTraitement(String id) async {
    if (kDebugMode) {
      print('DELETING TRAITEMENT: id=$id');
    }

    final response = await _apiClient.delete(
      '${AppConstants.traitementsEndpoint}/$id',
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    } else if (response == null) {
      return {'message': 'Traitement deleted successfully'};
    }

    throw Exception('Invalid response format: $response');
  }
}