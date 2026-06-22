import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asthmaguard2/services/direct_notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('en');

  // Master Notification switch
  bool _notificationsEnabled = false;
  
  // New granular sub-category switches (Treatment & AI Predictions)
  bool _treatmentRemindersEnabled = true;
  bool _predictionAlertsEnabled = true;

  // Service instances
  final DirectNotificationService _notificationService = DirectNotificationService();

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get treatmentRemindersEnabled => _treatmentRemindersEnabled;
  bool get predictionAlertsEnabled => _predictionAlertsEnabled;

  // Getter to access the notification service
  DirectNotificationService get notificationService => _notificationService;

  SettingsProvider() {
    _loadPreferences();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    // Initialize notification service
    await _notificationService.init();

    // Load global master notification preference
    final prefs = await _notificationService.loadNotificationPreferences();
    _notificationsEnabled = prefs['enabled'] as bool? ?? false;

    // Load sub-category preferences from SharedPreferences
    final sharedPrefs = await SharedPreferences.getInstance();
    _treatmentRemindersEnabled = sharedPrefs.getBool('treatment_reminders_enabled') ?? true;
    _predictionAlertsEnabled = sharedPrefs.getBool('prediction_alerts_enabled') ?? true;

    notifyListeners();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // Load theme preference
    final themePref = prefs.getString('theme_mode');
    if (themePref != null) {
      _themeMode = themePref == 'dark'
          ? ThemeMode.dark
          : themePref == 'light'
              ? ThemeMode.light
              : ThemeMode.system;
    }

    // Load language preference
    final langPref = prefs.getString('language');
    if (langPref != null) {
      _locale = Locale(langPref, '');
    }

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'theme_mode',
      mode == ThemeMode.dark
          ? 'dark'
          : mode == ThemeMode.light
              ? 'light'
              : 'system',
    );
  }

  bool _needsRebuild = false;
  bool get needsRebuild => _needsRebuild;

  void resetRebuildFlag() {
    _needsRebuild = false;
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale.languageCode == locale.languageCode) return;

    debugPrint('Changing locale from ${_locale.languageCode} to ${locale.languageCode}');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', locale.languageCode);

    _locale = locale;
    _needsRebuild = true;

    notifyListeners();
  }

  String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'fr':
        return 'Français';
      case 'ar':
        return 'العربية';
      default:
        return 'English';
    }
  }

  Locale getLocaleFromLanguageName(String languageName) {
    switch (languageName) {
      case 'English':
        return const Locale('en', '');
      case 'Français':
        return const Locale('fr', '');
      case 'العربية':
        return const Locale('ar', '');
      default:
        return const Locale('en', '');
    }
  }

  /// Toggle global master notifications on/off
  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) return;

    _notificationsEnabled = enabled;

    // Auto-disable or enable sub-categories contextually
    if (!enabled) {
      _treatmentRemindersEnabled = false;
      _predictionAlertsEnabled = false;
    } else {
      _treatmentRemindersEnabled = true;
      _predictionAlertsEnabled = true;
    }

    notifyListeners();

    // Persist sub-switches states locally
    final sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.setBool('treatment_reminders_enabled', _treatmentRemindersEnabled);
    await sharedPrefs.setBool('prediction_alerts_enabled', _predictionAlertsEnabled);

    // Maintain a clean compatibility layer for the underlying service signature
    await _notificationService.saveNotificationPreferences(
      enabled: _notificationsEnabled,
      time: const TimeOfDay(hour: 9, minute: 0),
      frequency: DirectNotificationService.frequencyDaily,
    );
  }

  /// Toggle Treatment Medication reminders switch
  Future<void> setTreatmentRemindersEnabled(bool value) async {
    if (!_notificationsEnabled) return; 
    if (_treatmentRemindersEnabled == value) return;

    _treatmentRemindersEnabled = value;
    notifyListeners();

    final sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.setBool('treatment_reminders_enabled', value);
  }

  /// Toggle Air Quality / Environmental Prediction Alerts switch
  Future<void> setPredictionAlertsEnabled(bool value) async {
    if (!_notificationsEnabled) return; 
    if (_predictionAlertsEnabled == value) return;

    _predictionAlertsEnabled = value;
    notifyListeners();

    final sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.setBool('prediction_alerts_enabled', value);
  }

  /// Request notification permissions
  Future<bool> requestNotificationPermissions() async {
    return await _notificationService.requestPermission();
  }

  /// Check if notifications are allowed
  Future<bool> isNotificationAllowed() async {
    return await _notificationService.isNotificationAllowed();
  }

  /// Send a test notification
  Future<bool> sendTestNotification({String? title, String? body}) async {
    return await _notificationService.sendTestNotification(
      title: title,
      body: body,
    );
  }
}