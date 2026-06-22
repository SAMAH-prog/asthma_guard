import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/models/trigger.dart';
import 'package:asthmaguard2/utils/constants.dart';

class TriggerApi {
  final ApiClient _apiClient;

  TriggerApi(this._apiClient);

  Future<List<Trigger>> getTriggers() async {
    if (kDebugMode) {
      print('Getting triggers');
    }

    try {
      final response = await _apiClient.get(AppConstants.triggersEndpoint);

      if (kDebugMode) {
        print('API RESPONSE: $response');
      }

      if (response is List) {
        if (kDebugMode) {
          print('Response is a list with ${response.length} items');
        }
        return response.map((item) => Trigger.fromJson(item)).toList();
      } else if (response is Map) {
        if (response['data'] is List) {
          if (kDebugMode) {
            print('Response contains a data list with ${(response['data'] as List).length} items');
          }
          return (response['data'] as List).map((item) => Trigger.fromJson(item)).toList();
        } else if (response['triggers'] is List) {
          if (kDebugMode) {
            print('Response contains a triggers list with ${(response['triggers'] as List).length} items');
          }
          return (response['triggers'] as List).map((item) => Trigger.fromJson(item)).toList();
        } else {
          if (kDebugMode) {
            print('Response is a map but does not contain a data or triggers list');
          }
        }
      } else {
        if (kDebugMode) {
          print('Response is neither a list nor a map: ${response.runtimeType}');
        }
      }

      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getting triggers: $e');
      }
      rethrow;
    }
  }

  Future<Trigger> addTrigger({
    required String pollutant,
    required double threshold,
  }) async {
    if (kDebugMode) {
      print('API REQUEST: Adding trigger with pollutant: $pollutant, threshold: $threshold');
    }

    final Map<String, dynamic> requestBody = {
      'parameter': pollutant,  // Utiliser 'parameter' car c'est ce que l'API attend réellement
      'threshold': threshold,
    };

    if (kDebugMode) {
      print('API REQUEST BODY: $requestBody');
    }

    try {
      final response = await _apiClient.post(
        AppConstants.triggersEndpoint,
        body: requestBody,
      );

      if (kDebugMode) {
        print('API RESPONSE: $response');
      }

      return Trigger.fromJson(response['trigger'] ?? response);
    } catch (e) {
      if (kDebugMode) {
        print('API ERROR: $e');
      }
      rethrow;
    }
  }

  Future<Trigger> updateTrigger({
    required String id,
    required double threshold,
    String? severity,
  }) async {
    final Map<String, dynamic> body = {
      'threshold': threshold,
    };

    if (severity != null) {
      body['severity'] = severity;
    }

    final response = await _apiClient.patch(
      '${AppConstants.triggersEndpoint}/$id',
      body: body,
    );

    return Trigger.fromJson(response['trigger'] ?? response);
  }

  Future<void> deleteTrigger(String id) async {
    await _apiClient.delete('${AppConstants.triggersEndpoint}/$id');
  }
}
