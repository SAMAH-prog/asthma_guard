import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/trigger_api.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/models/trigger.dart';
import 'package:asthmaguard2/utils/constants.dart';

enum TriggerStatus {
  initial,
  loading,
  loaded,
  error,
}

class TriggerProvider with ChangeNotifier {
  final TriggerApi _triggerApi;

  TriggerStatus _status = TriggerStatus.initial;
  List<Trigger> _triggers = [];
  String? _errorMessage;

  TriggerProvider(this._triggerApi);

  TriggerStatus get status => _status;
  List<Trigger> get triggers => _triggers;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTriggers() async {
    try {
      _status = TriggerStatus.loading;
      notifyListeners();

      final triggers = await _triggerApi.getTriggers();

      _triggers = triggers;
      _status = TriggerStatus.loaded;
    } catch (e) {
      _status = TriggerStatus.error;
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<bool> addTrigger({
    required String pollutant,
    required double threshold,
  }) async {
    try {
      if (kDebugMode) {
        print('TriggerProvider: Adding trigger with pollutant: $pollutant, threshold: $threshold');
      }

      _status = TriggerStatus.loading;
      notifyListeners();

      // Vérifier que le polluant est valide
      if (!AppConstants.pollutantTypes.contains(pollutant)) {
        if (kDebugMode) {
          print('TriggerProvider: Invalid parameter type: $pollutant');
          print('TriggerProvider: Valid parameter types: ${AppConstants.pollutantTypes}');
        }
        throw ApiException(
          statusCode: 400,
          message: 'Invalid parameter type. Must be one of: ${AppConstants.pollutantTypes.join(", ")}',
        );
      }

      final trigger = await _triggerApi.addTrigger(
        pollutant: pollutant,
        threshold: threshold,
      );

      if (kDebugMode) {
        print('TriggerProvider: Trigger added successfully: ${trigger.id}');
        print('TriggerProvider: Trigger details: ${trigger.toJson()}');
      }

      _triggers.add(trigger);
      _status = TriggerStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('TriggerProvider: Error adding trigger: $e');

        // Afficher plus de détails si c'est une ApiException
        if (e is ApiException && e.errors != null) {
          print('TriggerProvider: API Error details: ${e.errors}');
        }
      }

      _status = TriggerStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTrigger({
    required String id,
    required double threshold,
    String? severity,
  }) async {
    try {
      _status = TriggerStatus.loading;
      notifyListeners();

      final updatedTrigger = await _triggerApi.updateTrigger(
        id: id,
        threshold: threshold,
        severity: severity,
      );

      final index = _triggers.indexWhere((t) => t.id.toString() == id);
      if (index != -1) {
        _triggers[index] = updatedTrigger;
      }

      _status = TriggerStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = TriggerStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTrigger(String id) async {
    try {
      _status = TriggerStatus.loading;
      notifyListeners();

      await _triggerApi.deleteTrigger(id);

      _triggers.removeWhere((t) => t.id.toString() == id);
      _status = TriggerStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = TriggerStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
