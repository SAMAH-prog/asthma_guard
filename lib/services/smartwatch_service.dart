import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:huawei_health/huawei_health.dart' as huawei_health;
import 'package:permission_handler/permission_handler.dart';

import '../models/watch_health_data.dart';

/// Statut de la connexion à la montre / écosystème santé.
enum SmartwatchConnectionStatus { disconnected, connecting, connected, error }

class SmartwatchService {
  SmartwatchService._();

  static final SmartwatchService instance = SmartwatchService._();

  // Utilise l'API moderne du package `health` (instance `Health`).
  final Health _health = Health();
  SmartwatchConnectionStatus connectionStatus =
      SmartwatchConnectionStatus.disconnected;
  WatchHealthData? lastWatchHealthData;

  final StreamController<WatchHealthData?> _dataStreamController =
      StreamController.broadcast();

  Stream<WatchHealthData?> get dataStream => _dataStreamController.stream;

  Timer? _refreshTimer;
  bool _isAuthorized = false;
  String lastErrorMessage = '';

  /// Connexion et autorisation avec l’écosystème santé.
  Future<bool> connect() async {
    connectionStatus = SmartwatchConnectionStatus.connecting;
    lastErrorMessage = '';
    _notifyStatusChanged();

    try {
      await _health.configure();

      final healthAvailable = await _health.isHealthConnectAvailable();
      if (!healthAvailable) {
        final huaweiAuthorized = await _requestHuaweiHealthAuthorization();
        if (huaweiAuthorized) {
          _isAuthorized = true;
          connectionStatus = SmartwatchConnectionStatus.connected;
          _notifyStatusChanged();
          await refreshData();
          await startPeriodicRefresh();
          return true;
        }

        lastErrorMessage =
            'Health Connect n\'est pas disponible ou n\'est pas configuré sur cet appareil. Si vous utilisez Huawei Health, ouvrez la page d’autorisation Huawei puis réessayez.';
        connectionStatus = SmartwatchConnectionStatus.error;
        _notifyStatusChanged();
        return false;
      }

      final permissionsGranted = await _requestPermissions();
      if (!permissionsGranted) {
        lastErrorMessage =
            'Les permissions nécessaires sont refusées. Autorisez-les puis réessayez.';
        connectionStatus = SmartwatchConnectionStatus.error;
        _notifyStatusChanged();
        return false;
      }

      final primaryTypes = <HealthDataType>[
        HealthDataType.HEART_RATE,
        HealthDataType.BLOOD_OXYGEN,
        HealthDataType.RESTING_HEART_RATE,
        HealthDataType.SLEEP_ASLEEP,
        HealthDataType.SLEEP_AWAKE,
        HealthDataType.STEPS,
      ];

      final alreadyGranted = await _health.hasPermissions(primaryTypes);
      if (alreadyGranted == true) {
        _isAuthorized = true;
      } else {
        _isAuthorized = await _requestHealthAuthorization();
      }

      if (!_isAuthorized) {
        lastErrorMessage =
            'L’autorisation d’accès aux données santé n’a pas été accordée. Sur Huawei, ouvrez Huawei Health → Profil → Autorisation et partage des données, puis autorisez AsthmaGuard. Si l’app n’apparaît pas, ouvrez Health Connect et autorisez aussi les données nécessaires.';
        connectionStatus = SmartwatchConnectionStatus.error;
        _notifyStatusChanged();
        return false;
      }

      connectionStatus = SmartwatchConnectionStatus.connected;
      _notifyStatusChanged();

      await refreshData();
      await startPeriodicRefresh();

      return true;
    } catch (error, stackTrace) {
      lastErrorMessage = 'Connexion smartwatch impossible: $error';
      debugPrint('SmartwatchService.connect error: $error');
      debugPrint('$stackTrace');
      connectionStatus = SmartwatchConnectionStatus.error;
      _notifyStatusChanged();
      return false;
    }
  }

  Future<bool> _requestHuaweiHealthAuthorization() async {
    if (!Platform.isAndroid) {
      return false;
    }

    try {
      final scopes = <huawei_health.Scope>[
        huawei_health.Scope.HEALTHKIT_STEP_READ,
        huawei_health.Scope.HEALTHKIT_STEP_WRITE,
        huawei_health.Scope.HEALTHKIT_HEARTRATE_READ,
        huawei_health.Scope.HEALTHKIT_HEARTRATE_WRITE,
        huawei_health.Scope.HEALTHKIT_SLEEP_READ,
        huawei_health.Scope.HEALTHKIT_SLEEP_WRITE,
        huawei_health.Scope.HEALTHKIT_DISTANCE_READ,
        huawei_health.Scope.HEALTHKIT_DISTANCE_WRITE,
        huawei_health.Scope.HEALTHKIT_ACTIVITY_RECORD_READ,
        huawei_health.Scope.HEALTHKIT_ACTIVITY_RECORD_WRITE,
      ];

      await huawei_health.SettingController.requestAuthorizationIntent(
        scopes,
        true,
      );

      final isAuthorized =
          await huawei_health.SettingController.getHealthAppAuthorization();
      if (isAuthorized) {
        return true;
      }

      lastErrorMessage =
          'L’autorisation Huawei Health n’a pas encore été confirmée. Autorisez AsthmaGuard dans Huawei Health puis réessayez.';
      return false;
    } catch (error) {
      debugPrint('SmartwatchService Huawei auth error: $error');
      lastErrorMessage =
          'Impossible d’ouvrir la page d’autorisation Huawei Health: $error';
      return false;
    }
  }

  Future<bool> _requestPermissions() async {
    if (Platform.isIOS) {
      return true;
    }

    final permissions = <Permission>[
      Permission.activityRecognition,
      Permission.sensors,
    ];

    final statuses = await permissions.request();
    for (final status in statuses.entries) {
      final permission = status.key;
      final permissionStatus = status.value;

      if (!permissionStatus.isGranted && !permissionStatus.isLimited) {
        debugPrint(
          'Permission denied for ${permission.toString()}: $permissionStatus',
        );
        return false;
      }
    }

    return true;
  }

  Future<bool> _requestHealthAuthorization() async {
    final primaryTypes = <HealthDataType>[
      HealthDataType.HEART_RATE,
      HealthDataType.BLOOD_OXYGEN,
      HealthDataType.RESTING_HEART_RATE,
      HealthDataType.SLEEP_ASLEEP,
      HealthDataType.SLEEP_AWAKE,
      HealthDataType.STEPS,
    ];

    try {
      try {
        final batchAuthorized = await _health.requestAuthorization(
          primaryTypes,
        );
        if (batchAuthorized) {
          return true;
        }
      } catch (error) {
        debugPrint(
          'SmartwatchService: batch requestAuthorization failed, falling back to per-type checks: $error',
        );
      }

      for (final type in primaryTypes) {
        try {
          final authorized = await _health.requestAuthorization([type]);
          if (authorized) {
            return true;
          }
        } catch (error) {
          debugPrint(
            'SmartwatchService: requestAuthorization($type) failed: $error',
          );
        }
      }

      for (final type in primaryTypes) {
        try {
          final hasAccess = await _health.hasPermissions([type]);
          if (hasAccess == true) {
            return true;
          }
        } catch (error) {
          debugPrint('SmartwatchService: hasPermissions($type) failed: $error');
        }
      }

      lastErrorMessage =
          'Impossible d’obtenir l’autorisation pour les données santé principales.';
      return false;
    } catch (error) {
      lastErrorMessage = 'Erreur d’autorisation santé: $error';
      debugPrint('SmartwatchService authorization failed: $error');
      return false;
    }
  }

  Future<void> startPeriodicRefresh({
    Duration interval = const Duration(minutes: 15),
  }) async {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(interval, (_) async {
      await refreshData();
    });
  }

  Future<WatchHealthData?> refreshData() async {
    if (!_isAuthorized) {
      return null;
    }

    try {
      final data = await _fetchHealthData();
      lastWatchHealthData = data;
      _dataStreamController.add(data);
      return data;
    } catch (error, stackTrace) {
      debugPrint('SmartwatchService.refreshData error: $error');
      debugPrint('$stackTrace');
      return null;
    }
  }

  Future<WatchHealthData> _fetchHealthData() async {
    final now = DateTime.now();
    final oneHourAgo = now.subtract(const Duration(hours: 1));
    final thirtyMinutesAgo = now.subtract(const Duration(minutes: 30));
    final twentyFourHoursAgo = now.subtract(const Duration(hours: 24));

    final heartRateData = await _readHealthData(
      HealthDataType.HEART_RATE,
      oneHourAgo,
      now,
    );
    final restingHrData = await _readHealthData(
      HealthDataType.RESTING_HEART_RATE,
      oneHourAgo,
      now,
    );
    final spo2Data = await _readHealthData(
      HealthDataType.BLOOD_OXYGEN,
      twentyFourHoursAgo,
      now,
    );
    final sleepAsleepData = await _readHealthData(
      HealthDataType.SLEEP_ASLEEP,
      twentyFourHoursAgo,
      now,
    );
    final sleepAwakeData = await _readHealthData(
      HealthDataType.SLEEP_AWAKE,
      twentyFourHoursAgo,
      now,
    );
    final stepsData = await _readHealthData(
      HealthDataType.STEPS,
      thirtyMinutesAgo,
      now,
    );

    final double? restingHeartRate =
        _averageValues(restingHrData) ?? _averageValues(heartRateData);
    final double? heartRateAverage1h = _averageValues(heartRateData);
    final double? spo2 = _averageValues(spo2Data);
    final int nocturnalAwakenings = sleepAwakeData.length;
    final int stepsLast30Minutes = _sumSteps(stepsData);
    final int activeMinutesLast30Minutes = _estimateActiveMinutesFromSteps(
      stepsData,
    );
    final Duration sleepDuration = _sumSleepDuration(sleepAsleepData);

    final List<WatchHealthDataSample> recentHistory = <WatchHealthDataSample>[
      ..._historySamples(heartRateData, 'FC'),
      ..._historySamples(spo2Data, 'SpO₂'),
    ];

    return WatchHealthData(
      timestamp: now,
      restingHeartRate: restingHeartRate,
      heartRateAverage1h: heartRateAverage1h,
      spo2: spo2,
      nocturnalAwakenings: nocturnalAwakenings,
      stepsLast30Minutes: stepsLast30Minutes,
      activeMinutesLast30Minutes: activeMinutesLast30Minutes,
      sleepDuration: sleepDuration > Duration.zero ? sleepDuration : null,
      recent24hHistory: recentHistory,
    );
  }

  Future<List<HealthDataPoint>> _readHealthData(
    HealthDataType type,
    DateTime start,
    DateTime end,
  ) async {
    try {
      final data = await _health.getHealthDataFromTypes(
        startTime: start,
        endTime: end,
        types: [type],
      );
      return data.where((point) => _toDouble(point.value) != null).toList();
    } catch (error) {
      debugPrint('SmartwatchService._readHealthData($type) error: $error');
      return <HealthDataPoint>[];
    }
  }

  double? _averageValues(List<HealthDataPoint> data) {
    if (data.isEmpty) {
      return null;
    }
    final values = data
        .map((point) => _toDouble(point.value))
        .whereType<double>()
        .toList();
    if (values.isEmpty) {
      return null;
    }
    return values.reduce((a, b) => a + b) / values.length;
  }

  int _sumSteps(List<HealthDataPoint> data) {
    return data.fold(0, (sum, point) {
      final value = _toDouble(point.value);
      return sum + (value?.round() ?? 0);
    });
  }

  int _estimateActiveMinutesFromSteps(List<HealthDataPoint> stepsData) {
    if (stepsData.isEmpty) {
      return 0;
    }

    final totalSteps = _sumSteps(stepsData);
    return (totalSteps / 120).round();
  }

  Duration _sumSleepDuration(List<HealthDataPoint> sleepData) {
    return sleepData.fold(Duration.zero, (acc, point) {
      return acc + point.dateTo.difference(point.dateFrom);
    });
  }

  List<WatchHealthDataSample> _historySamples(
    List<HealthDataPoint> data,
    String type,
  ) {
    return data.map((point) {
      final value = _toDouble(point.value) ?? 0.0;
      return WatchHealthDataSample(
        type: type,
        timestamp: point.dateFrom,
        value: value,
      );
    }).toList();
  }

  double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  void _notifyStatusChanged() {
    _dataStreamController.add(lastWatchHealthData);
  }

  void dispose() {
    _refreshTimer?.cancel();
    _dataStreamController.close();
  }
}
