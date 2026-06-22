import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Payload prefix constants — used by NotificationNavigation to identify
/// prediction alert types and route to the correct PredictionScreen tab.
class PredictionPayload {
  /// Routes to PredictionScreen → ShortTerm tab (index 1)
  static const String crisisPrefix = 'prediction_crisis:';

  /// Routes to PredictionScreen → Environmental tab (index 2)
  static const String environmentalPrefix = 'prediction_env:';
}

/// Singleton service that handles two distinct prediction notification channels:
///
///   Channel A — Imminent Crisis Alert  (HIGH importance, id range 2000–2999)
///   Channel B — Environmental Risk Alert (DEFAULT importance, id range 3000–3999)
///
/// Architecture mirrors [TraitementNotificationService] for consistency.
class PredictionNotificationService {
  static final PredictionNotificationService instance =
      PredictionNotificationService._();
  PredictionNotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  tz.Location? _localLocation;

  // ── Channel A: Imminent Crisis ──────────────────────────────────────────
  static const String crisisChannelId = 'prediction_crisis_channel';
  static const String crisisChannelName = 'Alertes de Crise Imminente';
  static const String crisisChannelDescription =
      'Alertes urgentes basées sur la progression rapide des symptômes ou les capteurs';

  // ── Channel B: Environmental Risk ───────────────────────────────────────
  static const String envChannelId = 'prediction_env_channel';
  static const String envChannelName = 'Alertes Risque Environnemental';
  static const String envChannelDescription =
      'Alertes basées sur les facteurs environnementaux (PM2.5, Ozone, etc.)';

  // ── Notification ID ranges ───────────────────────────────────────────────
  static const int _crisisBaseId = 2000;
  static const int _envBaseId = 3000;

  // ── Initialization ───────────────────────────────────────────────────────

  Future<void> init() async {
    if (_initialized) return;

    await _configureLocalTimeZone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _notifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    await _createChannels();
    _initialized = true;
  }

  /// Called when the user taps a prediction notification.
  /// Navigation is handled by [NotificationNavigation]; we just log here.
  void _onNotificationResponse(NotificationResponse details) {
    debugPrint('[PredictionNotificationService] tapped: ${details.payload}');
    // The actual routing is done in NotificationNavigation._handlePayload()
    // which watches onDidReceiveNotificationResponse from both services.
  }

  Future<void> _configureLocalTimeZone() async {
    tzdata.initializeTimeZones();
    try {
      final String timeZoneName = (await FlutterTimezone.getLocalTimezone()).identifier;
      _localLocation = tz.getLocation(timeZoneName);
    } catch (e) {
      debugPrint('[PredictionNotificationService] Unable to get timezone: $e');
      _localLocation = tz.local;
    }
  }

  Future<void> _createChannels() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    // Channel A — HIGH importance (shows as heads-up notification)
    await android.createNotificationChannel(const AndroidNotificationChannel(
      crisisChannelId,
      crisisChannelName,
      description: crisisChannelDescription,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    ));

    // Channel B — DEFAULT importance
    await android.createNotificationChannel(const AndroidNotificationChannel(
      envChannelId,
      envChannelName,
      description: envChannelDescription,
      importance: Importance.defaultImportance,
      playSound: true,
    ));
  }

  Future<bool> requestPermission() async {
    await init();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final darwin = _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    final bool androidGranted =
        await android?.requestNotificationsPermission() ?? true;
    await android?.requestExactAlarmsPermission();

    final bool darwinGranted = await darwin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;

    return androidGranted && darwinGranted;
  }

  // ── Channel A: Imminent Crisis Alert ─────────────────────────────────────

  /// Shows an immediate imminent-crisis notification.
  ///
  /// [payload] is freeform data appended after [PredictionPayload.crisisPrefix],
  /// e.g. `"prediction_crisis:sensor_spike"`.
  Future<void> showCrisisAlert({
    String? customTitle,
    String? customBody,
    String payloadData = '',
    int idOffset = 0,
  }) async {
    await init();

    const title = 'Urgent Alert - AsthmaGuard';
    const body =
        'Risque de crise imminent détecté. Vérifiez vos médicaments.';

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        crisisChannelId,
        crisisChannelName,
        channelDescription: crisisChannelDescription,
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        // Red accent for urgency
        color: const Color(0xFFD32F2F),
        // Use a warning icon; falls back to app icon on older launchers
        icon: '@mipmap/ic_launcher',
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        styleInformation: BigTextStyleInformation(
          customBody ?? body,
          contentTitle: customTitle ?? title,
          summaryText: '⚠️ Crise asthmatique imminente',
        ),
        ticker: 'Alerte de crise',
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.critical,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final payload = '${PredictionPayload.crisisPrefix}$payloadData';

    try {
      await _notifications.show(
        id: _crisisBaseId + idOffset,
        title: customTitle ?? title,
        body: customBody ?? body,
        notificationDetails: details,
        payload: payload,
      );
      if (kDebugMode) {
        debugPrint(
            '[PredictionNotificationService] Crisis alert shown, payload=$payload');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[PredictionNotificationService] Failed to show crisis alert: $e');
      }
    }
  }

  /// Schedules a crisis alert at a future [scheduledDate].
  Future<void> scheduleCrisisAlert({
    required tz.TZDateTime scheduledDate,
    String? customTitle,
    String? customBody,
    String payloadData = '',
    int idOffset = 1,
  }) async {
    await init();
    if (_localLocation == null) await _configureLocalTimeZone();
    if (_localLocation == null) return;

    const title = 'Urgent Alert - AsthmaGuard';
    const body =
        'Risque de crise imminent détecté. Vérifiez vos médicaments.';

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        crisisChannelId,
        crisisChannelName,
        channelDescription: crisisChannelDescription,
        importance: Importance.max,
        priority: Priority.max,
        color: const Color(0xFFD32F2F),
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(
          customBody ?? body,
          contentTitle: customTitle ?? title,
          summaryText: '⚠️ Crise asthmatique imminente',
        ),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.critical,
      ),
    );

    try {
      await _notifications.zonedSchedule(
        id: _crisisBaseId + idOffset,
        title: customTitle ?? title,
        body: customBody ?? body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '${PredictionPayload.crisisPrefix}$payloadData',
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[PredictionNotificationService] Failed to schedule crisis alert: $e');
      }
    }
  }

  // ── Channel B: Environmental Risk Alert ──────────────────────────────────

  /// Shows an immediate environmental-risk notification.
  ///
  /// Pass dynamic [pm25Level] / [ozoneLevel] for body interpolation.
  Future<void> showEnvironmentalAlert({
    String? customTitle,
    String? customBody,
    String pm25Level = 'Élevé',
    String payloadData = '',
    int idOffset = 0,
  }) async {
    await init();

    const title = 'Alarme Qualité de l\'air - AsthmaGuard';
    final body =
        "Qualité de l'air médiocre détectée (PM2.5: $pm25Level). Évitez les activités extérieures.";

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        envChannelId,
        envChannelName,
        channelDescription: envChannelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        playSound: true,
        // Orange accent for environment
        color: const Color(0xFFF57C00),
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(
          customBody ?? body,
          contentTitle: customTitle ?? title,
          summaryText: '🌿 Qualité de l\'air',
        ),
        ticker: 'Alerte qualité de l\'air',
        category: AndroidNotificationCategory.status,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.active,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final payload = '${PredictionPayload.environmentalPrefix}$payloadData';

    try {
      await _notifications.show(
        id: _envBaseId + idOffset,
        title: customTitle ?? title,
        body: customBody ?? body,
        notificationDetails: details,
        payload: payload,
      );
      if (kDebugMode) {
        debugPrint(
            '[PredictionNotificationService] Env alert shown, payload=$payload');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[PredictionNotificationService] Failed to show env alert: $e');
      }
    }
  }

  /// Schedules an environmental alert at a future [scheduledDate].
  Future<void> scheduleEnvironmentalAlert({
    required tz.TZDateTime scheduledDate,
    String? customTitle,
    String? customBody,
    String pm25Level = 'Élevé',
    String payloadData = '',
    int idOffset = 1,
  }) async {
    await init();
    if (_localLocation == null) await _configureLocalTimeZone();
    if (_localLocation == null) return;

    const title = 'Alarme Qualité de l\'air - AsthmaGuard';
    final body =
        "Qualité de l'air médiocre détectée (PM2.5: $pm25Level). Évitez les activités extérieures.";

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        envChannelId,
        envChannelName,
        channelDescription: envChannelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        color: const Color(0xFFF57C00),
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(
          customBody ?? body,
          contentTitle: customTitle ?? title,
          summaryText: '🌿 Qualité de l\'air',
        ),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    try {
      await _notifications.zonedSchedule(
        id: _envBaseId + idOffset,
        title: customTitle ?? title,
        body: customBody ?? body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '${PredictionPayload.environmentalPrefix}$payloadData',
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[PredictionNotificationService] Failed to schedule env alert: $e');
      }
    }
  }

  // ── Cancel helpers ────────────────────────────────────────────────────────

  Future<void> cancelAllPredictionAlerts() async {
    await init();
    // Cancel a generous range covering both ID bands
    for (int i = 0; i < 10; i++) {
      await _notifications.cancel(id: _crisisBaseId + i);
      await _notifications.cancel(id: _envBaseId + i);
    }
    if (kDebugMode) {
      debugPrint(
          '[PredictionNotificationService] All prediction alerts cancelled');
    }
  }

  Future<void> cancelCrisisAlerts() async {
    await init();
    for (int i = 0; i < 10; i++) {
      await _notifications.cancel(id: _crisisBaseId + i);
    }
  }

  Future<void> cancelEnvironmentalAlerts() async {
    await init();
    for (int i = 0; i < 10; i++) {
      await _notifications.cancel(id: _envBaseId + i);
    }
  }
}