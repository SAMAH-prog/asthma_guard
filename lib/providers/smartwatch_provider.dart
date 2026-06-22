import 'package:flutter/material.dart';

import '../models/watch_health_data.dart';
import '../services/smartwatch_service.dart';

/// Provider pour piloter la connexion à la smartwatch depuis l’interface.
enum SmartwatchProviderStatus { idle, loading, connected, disconnected, error }

class SmartwatchProvider extends ChangeNotifier {
  SmartwatchProvider() {
    SmartwatchService.instance.dataStream.listen((data) {
      if (data != null) {
        watchHealthData = data;
      }
      notifyListeners();
    });
  }

  SmartwatchProviderStatus status = SmartwatchProviderStatus.idle;
  String? errorMessage;
  WatchHealthData? watchHealthData;

  Future<void> connectWatch() async {
    status = SmartwatchProviderStatus.loading;
    errorMessage = null;
    notifyListeners();

    final success = await SmartwatchService.instance.connect();
    if (success) {
      status = SmartwatchProviderStatus.connected;
      watchHealthData = SmartwatchService.instance.lastWatchHealthData;
      errorMessage = null;
    } else {
      status = SmartwatchProviderStatus.error;
      errorMessage = SmartwatchService.instance.lastErrorMessage.isNotEmpty
          ? SmartwatchService.instance.lastErrorMessage
          : 'Impossible de connecter la smartwatch. Vérifiez les autorisations et réessayez.';
    }

    notifyListeners();
  }

  Future<void> refreshWatchData() async {
    status = SmartwatchProviderStatus.loading;
    notifyListeners();

    final data = await SmartwatchService.instance.refreshData();
    if (data != null) {
      watchHealthData = data;
      status = SmartwatchProviderStatus.connected;
      errorMessage = null;
    } else {
      status = SmartwatchProviderStatus.error;
      errorMessage = SmartwatchService.instance.lastErrorMessage.isNotEmpty
          ? SmartwatchService.instance.lastErrorMessage
          : 'Impossible de récupérer les données. Vérifiez la connexion ou les autorisations.';
    }

    notifyListeners();
  }
}
