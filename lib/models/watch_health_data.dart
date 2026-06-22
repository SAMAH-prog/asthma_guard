import 'package:flutter/foundation.dart';

/// Modèle de données synchronisées depuis la smartwatch / l’écosystème santé.
class WatchHealthData {
  const WatchHealthData({
    required this.timestamp,
    this.restingHeartRate,
    this.heartRateAverage1h,
    this.heartRateVariability,
    this.spo2,
    this.nocturnalAwakenings,
    this.stepsLast30Minutes,
    this.activeMinutesLast30Minutes,
    this.stressScore,
    this.sleepDuration,
    this.recent24hHistory = const [],
  });

  final DateTime timestamp;
  final double? restingHeartRate;
  final double? heartRateAverage1h;
  final double? heartRateVariability;
  final double? spo2;
  final int? nocturnalAwakenings;
  final int? stepsLast30Minutes;
  final int? activeMinutesLast30Minutes;
  final double? stressScore;
  final Duration? sleepDuration;
  final List<WatchHealthDataSample> recent24hHistory;

  bool get hasMeaningfulData {
    return restingHeartRate != null || spo2 != null || sleepDuration != null;
  }
}

/// Échantillon de données de la montre pour l’historique 24h.
@immutable
class WatchHealthDataSample {
  const WatchHealthDataSample({
    required this.type,
    required this.timestamp,
    required this.value,
  });

  final String type;
  final DateTime timestamp;
  final double value;
}
