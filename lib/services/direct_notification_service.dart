import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

/// Un service de notification simplifié qui utilise des boîtes de dialogue pour simuler les notifications.
class DirectNotificationService {
  static final DirectNotificationService _instance = DirectNotificationService._internal();
  factory DirectNotificationService() => _instance;
  DirectNotificationService._internal();

  // Notification timing preferences keys
  static const String notificationsEnabledKey = 'notifications_enabled';
  static const String notificationTimeKey = 'notification_time';
  static const String notificationFrequencyKey = 'notification_frequency';

  // Notification frequency options
  static const String frequencyDaily = 'daily';
  static const String frequencyTwiceDaily = 'twice_daily';
  static const String frequencyHourly = 'hourly';

  bool _isInitialized = false;
  
  // Callback for when a notification would be triggered
  Function(String title, String body)? _onNotificationCallback;
  
  // Global navigator key to access navigation from anywhere
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Initialize the notification service
  Future<bool> init() async {
    if (_isInitialized) return true;

    try {
      _isInitialized = true;
      debugPrint('Direct notification service initialized successfully');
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
  }

  /// Send a test notification
  Future<bool> sendTestNotification({String? title, String? body}) async {
    try {
      // Utiliser les valeurs par défaut si non fournies
      final notificationTitle = title ?? 'Mise à jour prête pour l\'installation';
      final notificationBody = body ?? 'MàJ logicielle disponible.';
      
      // Appeler le callback si défini (pour la simulation dans l'interface)
      if (_onNotificationCallback != null) {
        _onNotificationCallback!(notificationTitle, notificationBody);
      }
      
      debugPrint('Test notification: This is a simulated notification');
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
}
