import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/traitement_api.dart';
import 'package:asthmaguard2/models/traitement.dart';
import 'package:asthmaguard2/services/traitement_notification_service.dart';

enum TraitementStatus {
  initial,
  loading,
  loaded,
  error,
}

class TraitementProvider with ChangeNotifier {
  final TraitementApi _traitementApi;
  final TraitementNotificationService _notificationService =
      TraitementNotificationService.instance;

  TraitementStatus _status = TraitementStatus.initial;
  List<Traitement> _traitements = [];
  String? _errorMessage;

  TraitementProvider(this._traitementApi);

  TraitementStatus get status => _status;
  List<Traitement> get traitements => _traitements;
  String? get errorMessage => _errorMessage;
  

  Future<void> fetchTraitements() async {
    try {
      _status = TraitementStatus.loading;
      _errorMessage = null;
      notifyListeners();

      if (kDebugMode) {
        print('FETCHING TRAITEMENTS');
      }

      final existingTraitementsById = {
        for (var traitement in _traitements)
          if (traitement.id != null) traitement.id!: traitement
      };

      final traitements = await _traitementApi.getTraitements();

      if (kDebugMode) {
        print('FETCHED ${traitements.length} TRAITEMENTS');
        for (var traitement in traitements) {
          print(
              'TRAITEMENT: id=${traitement.id}, nom=${traitement.nom}, dosage=${traitement.dosage}, posologie=${traitement.posologie}, isActif=${traitement.isActif}');
        }
      }

      _traitements = traitements.map((traitement) {
        if (traitement.id != null &&
            existingTraitementsById.containsKey(traitement.id!) &&
            !traitement.hasActiveField) {
          final previous = existingTraitementsById[traitement.id!]!;
          return traitement.copyWith(isActif: previous.isActif);
        }
        return traitement;
      }).toList();
      _status = TraitementStatus.loaded;
    } catch (e) {
      _status = TraitementStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('ERROR FETCHING TRAITEMENTS: $e');
      }
    } finally {
      notifyListeners();
    }
  }

  Future<bool> addTraitement({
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
    try {
      if (nom.isEmpty || nom.length > 255) {
        throw Exception(
            'Traitement name must not be empty and must not exceed 255 characters');
      }
      if (dosage.isEmpty || dosage.length > 100) {
        throw Exception(
            'Dosage must not be empty and must not exceed 100 characters');
      }
      if (posologie.isEmpty || posologie.length > 100) {
        throw Exception(
            'Posologie must not be empty and must not exceed 100 characters');
      }
      if (frequence.isEmpty || frequence.length > 100) {
        throw Exception(
            'Fréquence must not be empty and must not exceed 100 characters');
      }
      // `type` removed from treatments; no validation needed.

      _status = TraitementStatus.loading;
      notifyListeners();

      if (kDebugMode) {
        print(
            'ADDING TRAITEMENT: nom=$nom, dosage=$dosage, posologie=$posologie');
      }

      final traitement = await _traitementApi.addTraitement(
        nom: nom,
        dosage: dosage,
        posologie: posologie,
        frequence: frequence,
        dateDebut: dateDebut,
        duree: duree,
        stockRestant: stockRestant,
        isActif: isActif,
        notes: notes,
      );

      if (kDebugMode) {
        print(
            'TRAITEMENT AFTER ADD: id=${traitement.id}, nom=${traitement.nom}, isActif=${traitement.isActif}, duree=${traitement.duree}, frequence=${traitement.frequence}, dateDebut=${traitement.dateDebut}, notes=${traitement.notes}');
      }

      _traitements.add(traitement);

      if (isActif) {
        await _notificationService.scheduleTraitementNotifications(traitement);
      }

      _status = TraitementStatus.loaded;
      _errorMessage = null;

      if (kDebugMode) {
        print('TRAITEMENT ADDED SUCCESSFULLY: ${traitement.id}');
      }

      notifyListeners();
      return true;
    } catch (e) {
      _status = TraitementStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('ERROR ADDING TRAITEMENT: $e');
      }

      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTraitement({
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
    try {
      _status = TraitementStatus.loading;
      _errorMessage = null;
      notifyListeners();

      if (kDebugMode) {
        print(
            'UPDATING TRAITEMENT: id=$id, nom=$nom, dosage=$dosage, posologie=$posologie');
      }

      final updatedTraitement = await _traitementApi.updateTraitement(
        id: id,
        nom: nom,
        dosage: dosage,
        posologie: posologie,
        frequence: frequence,
        dateDebut: dateDebut,
        duree: duree,
        stockRestant: stockRestant,
        isActif: isActif,
        notes: notes,
      );

      if (kDebugMode) {
        print(
            'TRAITEMENT AFTER UPDATE: id=${updatedTraitement.id}, nom=${updatedTraitement.nom}, isActif=${updatedTraitement.isActif}, duree=${updatedTraitement.duree}, frequence=${updatedTraitement.frequence}, dateDebut=${updatedTraitement.dateDebut}, notes=${updatedTraitement.notes}');
      }

      if (isActif != null) {
        if (isActif) {
          await _notificationService
              .scheduleTraitementNotifications(updatedTraitement);
        } else {
          await _notificationService.cancelTraitementNotifications(id);
        }
      }

      final index = _traitements.indexWhere((t) => t.id?.toString() == id);
      if (index != -1) {
        _traitements[index] = updatedTraitement;
      } else {
        _traitements.add(updatedTraitement);
      }

      _status = TraitementStatus.loaded;

      if (kDebugMode) {
        print('TRAITEMENT UPDATED SUCCESSFULLY: ${updatedTraitement.id}');
      }

      notifyListeners();
      return true;
    } catch (e) {
      _status = TraitementStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('ERROR UPDATING TRAITEMENT: $e');
      }

      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTraitement(String id) async {
    try {
      _status = TraitementStatus.loading;
      _errorMessage = null;
      notifyListeners();

      if (kDebugMode) {
        print('DELETING TRAITEMENT: id=$id');
      }

      await _notificationService.cancelTraitementNotifications(id);
      final response = await _traitementApi.deleteTraitement(id);

      final index = _traitements.indexWhere((t) => t.id?.toString() == id);
      if (index != -1) {
        _traitements.removeAt(index);
      }

      _status = TraitementStatus.loaded;

      if (kDebugMode) {
        print('TRAITEMENT DELETED SUCCESSFULLY: $id');
        print('RESPONSE: $response');
      }

      notifyListeners();
      return true;
    } catch (e) {
      _status = TraitementStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('ERROR DELETING TRAITEMENT: $e');
      }

      notifyListeners();
      return false;
    }
  }
  // Inside TraitementProvider class
   Traitement? getNextTreatment() {
  // TODO: Implement real logic based on scheduled time
  if (traitements.isEmpty) return null;
  return traitements.first; // Temporary
}
}
