import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';

/// Classe utilitaire pour déboguer les problèmes de localisation
class LocalizationDebugger {
  /// Vérifie si les fichiers ARB sont correctement chargés
  static Future<void> checkArbFiles(BuildContext context) async {
    debugPrint('=== LOCALIZATION DEBUG ===');

    // Vérifier les locales supportées
    debugPrint('Supported locales: ${AppLocalizations.supportedLocales}');

    // Vérifier la locale actuelle
    final currentLocale = Localizations.localeOf(context);
    debugPrint('Current locale: $currentLocale');

    // Vérifier si AppLocalizations est disponible
    final appLocalizations = AppLocalizations.of(context);
    if (appLocalizations != null) {
      debugPrint('AppLocalizations is available');
      debugPrint('App title: ${appLocalizations.appTitle}');
      debugPrint('Settings: ${appLocalizations.settings}');
      debugPrint('Language: ${appLocalizations.language}');
    } else {
      debugPrint('ERROR: AppLocalizations is NOT available');
    }

    // Essayer de charger les fichiers ARB directement
    try {
      final enContent = await rootBundle.loadString('lib/l10n/app_en.arb');
      final enJson = json.decode(enContent);
      debugPrint('English ARB loaded successfully with ${enJson.length} keys');

      final frContent = await rootBundle.loadString('lib/l10n/app_fr.arb');
      final frJson = json.decode(frContent);
      debugPrint('French ARB loaded successfully with ${frJson.length} keys');

      final arContent = await rootBundle.loadString('lib/l10n/app_ar.arb');
      final arJson = json.decode(arContent);
      debugPrint('Arabic ARB loaded successfully with ${arJson.length} keys');
    } catch (e) {
      debugPrint('Error loading ARB files directly: $e');
    }

    // Essayer de charger les fichiers JSON depuis assets
    try {
      final enContent =
          await rootBundle.loadString('assets/translations/app_en.json');
      final enJson = json.decode(enContent);
      debugPrint('English JSON loaded successfully with ${enJson.length} keys');

      final frContent =
          await rootBundle.loadString('assets/translations/app_fr.json');
      final frJson = json.decode(frContent);
      debugPrint('French JSON loaded successfully with ${frJson.length} keys');

      final arContent =
          await rootBundle.loadString('assets/translations/app_ar.json');
      final arJson = json.decode(arContent);
      debugPrint('Arabic JSON loaded successfully with ${arJson.length} keys');
    } catch (e) {
      debugPrint('Error loading JSON files from assets: $e');
    }

    debugPrint('=== END LOCALIZATION DEBUG ===');
  }
}
