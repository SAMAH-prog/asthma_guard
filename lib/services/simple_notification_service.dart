import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:asthmaguard2/services/system_notification_helper.dart';

/// A simple notification service that uses Flutter's platform channels to show notifications.
/// This implementation avoids using external packages that might cause compilation issues.
class SimpleNotificationService {
  static final SimpleNotificationService _instance = SimpleNotificationService._internal();
  factory SimpleNotificationService() => _instance;
  SimpleNotificationService._internal();

  // Notification timing preferences keys
  static const String notificationsEnabledKey = 'notifications_enabled';
  static const String notificationTimeKey = 'notification_time';
  static const String notificationFrequencyKey = 'notification_frequency';

  // Notification frequency options
  static const String frequencyDaily = 'daily';
  static const String frequencyTwiceDaily = 'twice_daily';
  static const String frequencyHourly = 'hourly';

  bool _isInitialized = false;

  // Last notification time for simulating notification checks
  DateTime? _lastNotificationTime;

  // Callback for when a notification would be triggered
  Function(String title, String body)? _onNotificationCallback;

  /// Initialize the notification service
  Future<bool> init() async {
    if (_isInitialized) return true;

    try {
      _isInitialized = true;
      debugPrint('Simple notification service initialized successfully');
      return true;
    } catch (e) {
      debugPrint('Error initializing notification service: $e');
      return false;
    }
  }

  /// Set a callback to be called when a notification would be triggered
  void setNotificationCallback(Function(String title, String body) callback) {
    _onNotificationCallback = callback;
  }

  /// Request notification permissions
  Future<bool> requestPermission() async {
    // This is a simplified implementation that always returns true
    return true;
  }

  /// Check if notifications are allowed
  Future<bool> isNotificationAllowed() async {
    // This is a simplified implementation that always returns true
    return true;
  }

  /// Save notification preferences
  Future<void> saveNotificationPreferences({
    required bool enabled,
    required TimeOfDay time,
    required String frequency,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(notificationsEnabledKey, enabled);
    await prefs.setString(notificationTimeKey, '${time.hour}:${time.minute}');
    await prefs.setString(notificationFrequencyKey, frequency);

    debugPrint('Notification preferences saved: enabled=$enabled, time=${time.hour}:${time.minute}, frequency=$frequency');

    // If notifications are enabled, start checking for notifications
    if (enabled) {
      _startNotificationCheck();
    }
  }

  // Timer for checking notifications
  Timer? _notificationTimer;

  /// Start checking for notifications periodically
  void _startNotificationCheck() {
    // Cancel any existing timer
    _notificationTimer?.cancel();

    // Check for notifications every minute
    _notificationTimer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      final shouldShow = await shouldShowNotification();
      if (shouldShow) {
        _showNotification(
          'AsthmaGuard Reminder',
          'Time to check your air quality conditions',
        );
      }
    });
  }

  /// Stop checking for notifications
  void stopNotificationCheck() {
    _notificationTimer?.cancel();
    _notificationTimer = null;
  }

  /// Check if a notification should be shown based on the current time and preferences
  Future<bool> shouldShowNotification() async {
    final prefs = await loadNotificationPreferences();

    if (!prefs['enabled']) {
      return false;
    }

    final now = DateTime.now();
    final time = prefs['time'] as TimeOfDay;
    final frequency = prefs['frequency'] as String;

    // If we haven't shown a notification yet, or it's been more than a day
    if (_lastNotificationTime == null ||
        now.difference(_lastNotificationTime!).inHours >= 24) {

      // Check if it's time to show a notification based on the preferred time
      final preferredTime = DateTime(
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute
      );

      if (now.isAfter(preferredTime) &&
          now.difference(preferredTime).inMinutes < 5) {
        _lastNotificationTime = now;
        return true;
      }

      // For twice daily, check also 12 hours after the preferred time
      if (frequency == frequencyTwiceDaily) {
        final secondTime = preferredTime.add(const Duration(hours: 12));
        if (now.isAfter(secondTime) &&
            now.difference(secondTime).inMinutes < 5) {
          _lastNotificationTime = now;
          return true;
        }
      }

      // For hourly, check every hour
      if (frequency == frequencyHourly &&
          now.minute == time.minute) {
        _lastNotificationTime = now;
        return true;
      }
    }

    return false;
  }

  /// Show a notification
  Future<void> _showNotification(String title, String body) async {
    // Try to show a system notification
    bool success = await SystemNotificationHelper.showNotification(
      title: title,
      body: body,
    );

    // If system notification failed or if we have a callback, call it
    if (!success || _onNotificationCallback != null) {
      _onNotificationCallback?.call(title, body);
    }

    debugPrint('Notification shown: $title - $body (system: $success)');
  }

  /// Send a test notification
  Future<bool> sendTestNotification({String? title, String? body}) async {
    try {
      // Utiliser les valeurs par défaut si non fournies
      final notificationTitle = title ?? 'AsthmaGuard Test';
      final notificationBody = body ?? 'This is a test notification from AsthmaGuard';

      // Essayer d'envoyer une notification système
      bool systemResult = await SystemNotificationHelper.showNotification(
        title: notificationTitle,
        body: notificationBody,
      );

      // Appeler également le callback pour afficher dans l'interface
      if (_onNotificationCallback != null) {
        _onNotificationCallback!(notificationTitle, notificationBody);
      }

      debugPrint('Test notification sent. System notification: $systemResult');
      return true;
    } catch (e) {
      debugPrint('Error sending test notification: $e');
      return false;
    }
  }

  /// Load notification preferences
  Future<Map<String, dynamic>> loadNotificationPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(notificationsEnabledKey) ?? false;
    final timeString = prefs.getString(notificationTimeKey) ?? '9:0'; // Default to 9:00 AM
    final frequency = prefs.getString(notificationFrequencyKey) ?? frequencyDaily;

    // Parse time string
    final timeParts = timeString.split(':');
    final hour = int.tryParse(timeParts[0]) ?? 9;
    final minute = int.tryParse(timeParts[1]) ?? 0;
    final time = TimeOfDay(hour: hour, minute: minute);

    return {
      'enabled': enabled,
      'time': time,
      'frequency': frequency,
    };
  }

  /// Dispose the service
  void dispose() {
    stopNotificationCheck();
  }
}
