import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Classe singleton pour accéder aux traductions depuis n'importe où dans l'application
class LocalizationHelper {
  static final LocalizationHelper _instance = LocalizationHelper._internal();
  factory LocalizationHelper() => _instance;
  LocalizationHelper._internal();

  // Méthode statique pour accéder facilement à l'instance
  static LocalizationHelper get instance => _instance;

  Map<String, dynamic> _localizedValues = {};
  Locale _currentLocale = const Locale('en');
  bool _isInitialized = false;

  Locale get currentLocale => _currentLocale;

  Future<void> init(Locale locale) async {
    _currentLocale = locale;
    await _loadTranslations();
  }

  Future<void> changeLocale(Locale locale) async {
    if (_currentLocale.languageCode != locale.languageCode) {
      _currentLocale = locale;
      await _loadTranslations();
    }
  }

  Future<void> _loadTranslations() async {
    try {
      // Essayer de charger directement depuis le dossier l10n
      String jsonString = await rootBundle.loadString('lib/l10n/app_${_currentLocale.languageCode}.arb');
      _localizedValues = json.decode(jsonString);
      _isInitialized = true;
      debugPrint('Successfully loaded translations from l10n for ${_currentLocale.languageCode}');
    } catch (e) {
      debugPrint('Error loading translations from l10n: $e');
      try {
        // Essayer de charger depuis assets/translations
        String jsonString = await rootBundle.loadString('assets/translations/app_${_currentLocale.languageCode}.json');
        _localizedValues = json.decode(jsonString);
        _isInitialized = true;
        debugPrint('Successfully loaded translations from assets for ${_currentLocale.languageCode}');
      } catch (e2) {
        debugPrint('Error loading translations from assets: $e2');
        // En cas d'erreur, charger le fichier de traduction en anglais par défaut
        try {
          String jsonString = await rootBundle.loadString('lib/l10n/app_en.arb');
          _localizedValues = json.decode(jsonString);
          _isInitialized = true;
          debugPrint('Falling back to English translations');
        } catch (e3) {
          debugPrint('Error loading default translations: $e3');
          // Si tout échoue, utiliser des valeurs par défaut
          _useDefaultValues();
        }
      }
    }
  }

  void _useDefaultValues() {
    // Valeurs par défaut en anglais
    _localizedValues = {
      'settings': 'Settings',
      'theme': 'Theme',
      'language': 'Language',
      'darkMode': 'Dark Mode',
      'lightMode': 'Light Mode',
      'about': 'About',
      'version': 'Version',
    };
    _isInitialized = true;
  }

  String translate(String key) {
    if (!_isInitialized) {
      return key;
    }

    // Si la clé existe dans les traductions, la retourner
    if (_localizedValues.containsKey(key)) {
      return _localizedValues[key];
    }

    // Sinon, retourner la clé elle-même
    return key;
  }

  // Méthode pour obtenir les traductions spécifiques
  String get settings => translate('settings');
  String get theme => translate('theme');
  String get language => translate('language');
  String get darkMode => translate('darkMode');
  String get lightMode => translate('lightMode');
  String get about => translate('about');
  String get version => translate('version');

  // Traductions pour les informations sur l'asthme
  String get asthmaInfo => _getAsthmaInfo();
  String get whatIsAsthma => _getWhatIsAsthma();
  String get asthmaTriggers => _getAsthmaTriggers();
  String get managingAsthma => _getManagingAsthma();

  // Méthodes pour obtenir les traductions spécifiques à l'asthme selon la langue
  String _getAsthmaInfo() {
    switch (_currentLocale.languageCode) {
      case 'fr':
        return 'Informations sur l\'asthme';
      case 'ar':
        return 'معلومات عن الربو';
      default:
        return 'Asthma Information';
    }
  }

  String _getWhatIsAsthma() {
    switch (_currentLocale.languageCode) {
      case 'fr':
        return 'Qu\'est-ce que l\'asthme?';
      case 'ar':
        return 'ما هو الربو؟';
      default:
        return 'What is Asthma?';
    }
  }

  String _getAsthmaTriggers() {
    switch (_currentLocale.languageCode) {
      case 'fr':
        return 'Déclencheurs d\'asthme';
      case 'ar':
        return 'محفزات الربو';
      default:
        return 'Asthma Triggers';
    }
  }

  String _getManagingAsthma() {
    switch (_currentLocale.languageCode) {
      case 'fr':
        return 'Gestion de l\'asthme';
      case 'ar':
        return 'إدارة الربو';
      default:
        return 'Managing Asthma';
    }
  }
}
