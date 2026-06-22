import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/models/symptom.dart';
import 'package:asthmaguard2/utils/constants.dart';

class SymptomApi {
  final ApiClient _apiClient;

  SymptomApi(this._apiClient);

  Future<List<Symptom>> getSymptoms() async {
    if (kDebugMode) {
      print('GETTING SYMPTOMS');
    }

    try {
      final response = await _apiClient.get(AppConstants.symptomsEndpoint);

      if (kDebugMode) {
        print('SYMPTOMS RESPONSE: $response');
      }

      if (response is List) {
        return response.map((item) => Symptom.fromJson(item)).toList();
      } else if (response is Map) {
        if (response['data'] is List) {
          return (response['data'] as List)
              .map((item) => Symptom.fromJson(item))
              .toList();
        } else if (response['symptoms'] is List) {
          return (response['symptoms'] as List)
              .map((item) => Symptom.fromJson(item))
              .toList();
        }
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getting symptoms: $e');
      }
      rethrow;
    }
  }

  Future<Symptom> addSymptom(Symptom symptom) async {
    if (kDebugMode) {
      print('ADDING SYMPTOM: ${symptom.toCreateJson()}');
    }

    try {
      final response = await _apiClient.post(
        AppConstants.symptomsEndpoint,
        body: symptom.toCreateJson(),
      );

      if (kDebugMode) {
        print('ADD SYMPTOM RESPONSE: $response');
      }

      if (response is Map<String, dynamic>) {
        final Map<String, dynamic> data = response.containsKey('symptom')
            ? response['symptom'] as Map<String, dynamic>
            : response;
        return Symptom.fromJson(data);
      }
      throw Exception('Invalid response format');
    } catch (e) {
      if (kDebugMode) {
        print('Error adding symptom: $e');
      }
      rethrow;
    }
  }
}
