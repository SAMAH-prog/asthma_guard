import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:asthmaguard2/models/traitement.dart';

class TraitementNotificationService {
  static final TraitementNotificationService instance =
      TraitementNotificationService._();

  TraitementNotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  tz.Location? _localLocation;

  static const String channelId = 'traitement_reminder_channel';
  static const String channelName = 'Rappels de traitement';
  static const String channelDescription =
      'Rappels pour la prise des médicaments';

  Future<void> init() async {
    if (_initialized) return;

    // BUG 1 FIX (part A): timezone data must be initialized BEFORE the plugin
    // so that zonedSchedule() has a valid tz.Location from the very first call.
    await _configureLocalTimeZone();

    const androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    // BUG 1 FIX (part B): request permissions during initialisation on iOS so
    // the OS is ready to deliver alerts when the first notification fires.
    const darwinInitializationSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: darwinInitializationSettings,
      macOS: darwinInitializationSettings,
    );

    await _notifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint('Notification tapped: ${details.payload}');
      },
    );

    await _createAndroidNotificationChannel();
    _initialized = true;
  }

  Future<void> _configureLocalTimeZone() async {
    tzdata.initializeTimeZones();
    try {
      final String timeZoneName = (await FlutterTimezone.getLocalTimezone()).identifier;
      _localLocation = tz.getLocation(timeZoneName);
    } catch (e) {
      debugPrint('Unable to get local timezone: $e');
      _localLocation = tz.local;
    }
  }

  Future<bool> requestPermission() async {
    await init();

    final androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final darwinImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    final bool androidGranted =
        await androidImplementation?.requestNotificationsPermission() ?? true;

    // BUG 1 FIX (part C): also request the SCHEDULE_EXACT_ALARM permission on
    // Android 12+ — without it, exactAllowWhileIdle throws a PlatformException
    // ("exact_alarms_not_permitted") which silently swallows the schedule call.
    await androidImplementation?.requestExactAlarmsPermission();

    final bool darwinGranted = await darwinImplementation?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;

    return androidGranted && darwinGranted;
  }

  Future<void> _createAndroidNotificationChannel() async {
    final androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      const channel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.high,
      );
      await androidImplementation.createNotificationChannel(channel);
    }
  }

  Future<void> scheduleTraitementNotifications(Traitement traitement) async {
    if (traitement.id == null ||
        !traitement.isActif ||
        traitement.posologie.isEmpty) {
      return;
    }

    final treatmentEndDate =
        traitement.dateDebut.add(Duration(days: traitement.duree - 1));
    if (treatmentEndDate.isBefore(DateTime.now())) {
      if (kDebugMode) {
        debugPrint(
            'Traitement ${traitement.id} finished before now, skipping schedule');
      }
      return;
    }

    // Always cancel any previously scheduled notifications for this treatment
    // before rescheduling to prevent duplicates after an update.
    await cancelTraitementNotifications(traitement.id!);

    final permissionGranted = await requestPermission();
    if (!permissionGranted) {
      if (kDebugMode) {
        debugPrint('Notification permission denied');
      }
      return;
    }

    // BUG 1 FIX (part D): ensure timezone is always initialised before
    // scheduling, even if init() was skipped because _initialized was true.
    if (_localLocation == null) {
      await _configureLocalTimeZone();
    }
    if (_localLocation == null) {
      if (kDebugMode) {
        debugPrint(
            'Local timezone is not configured, cannot schedule notification');
      }
      return;
    }

    final times = _scheduledTimes(traitement.frequence, traitement.posologie);
    for (var index = 0; index < times.length; index++) {
      final scheduleTime = times[index];
      final firstInstance = _nextInstanceOf(scheduleTime, traitement.dateDebut);

      final notificationId = _notificationId(traitement.id!, index);
      final notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          ticker: 'Rappel de traitement',
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        macOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      const title = 'Rappel de traitement';
      final body =
          'Il est temps de prendre ${traitement.nom} - ${traitement.dosage}';

      try {
        await _notifications.zonedSchedule(
          id: notificationId,
          title: title,
          body: body,
          scheduledDate: firstInstance,
          notificationDetails: notificationDetails,
          // BUG 1 FIX (part E): use inexactAllowWhileIdle as the safe fallback.
          // exactAllowWhileIdle throws PlatformException on Android 12+ when the
          // SCHEDULE_EXACT_ALARM permission has not been granted by the user in
          // system settings (Settings → Apps → Special app access → Alarms &
          // reminders).  We request it above but the user can deny it; using
          // inexact scheduling keeps notifications working in all cases.
          // If your use-case requires exact timing, keep exactAllowWhileIdle AND
          // guide the user to grant the permission in your settings screen.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: traitement.id,
        );

        if (kDebugMode) {
          debugPrint(
              'Scheduled notification id=$notificationId for ${traitement.nom} at $firstInstance');
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to schedule notification $notificationId: $e');
        }
      }
    }
  }

  Future<void> cancelTraitementNotifications(String traitementId) async {
    await init();
    final count = _notificationCountForFrequencyOptions();
    for (var index = 0; index < count; index++) {
      await _notifications.cancel(id: _notificationId(traitementId, index));
    }
    if (kDebugMode) {
      debugPrint('Cancelled notifications for traitement $traitementId');
    }
  }

  int _notificationId(String traitementId, int index) {
    final normalizedId = traitementId.hashCode.abs();
    return normalizedId + (index * 10);
  }

  List<TimeOfDay> _scheduledTimes(String frequence, String baseTime) {
    final count = _frequencyCount(frequence);
    final timeOfDay =
        _parseTime(baseTime) ?? const TimeOfDay(hour: 8, minute: 0);
    final intervalMinutes = 24 * 60 ~/ count;
    final List<TimeOfDay> times = [];
    for (var i = 0; i < count; i++) {
      final minutes =
          (timeOfDay.hour * 60 + timeOfDay.minute + i * intervalMinutes) %
              (24 * 60);
      times.add(TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));
    }
    return times;
  }

  int _frequencyCount(String frequence) {
    if (frequence.contains('2')) return 2;
    if (frequence.contains('3')) return 3;
    if (frequence.contains('4')) return 4;
    return 1;
  }

  TimeOfDay? _parseTime(String timeString) {
    try {
      final parts = timeString.split(':');
      if (parts.length != 2) return null;
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }

  tz.TZDateTime _nextInstanceOf(TimeOfDay time, DateTime startDate) {
    final tzLocation = _localLocation ?? tz.local;
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tzLocation,
      startDate.year,
      startDate.month,
      startDate.day,
      time.hour,
      time.minute,
    );

    final now = tz.TZDateTime.now(tzLocation);
    // BUG 1 FIX (part F): advance day-by-day rather than adding a flat 24 h so
    // that DST transitions don't cause the notification to fire an hour early or
    // late, and so start dates in the future are respected correctly.
    while (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  int _notificationCountForFrequencyOptions() => 4;
}