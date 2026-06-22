import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

/// Initialise les ressources de localisation en préchargeant les fichiers ARB
Future<void> initializeLocalization() async {
  try {
    // Précharger les fichiers ARB
    final enContent = await _loadArbFile('lib/l10n/app_en.arb');
    final frContent = await _loadArbFile('lib/l10n/app_fr.arb');
    final arContent = await _loadArbFile('lib/l10n/app_ar.arb');

    // Vérifier que les fichiers ont été chargés correctement
    if (enContent != null && frContent != null && arContent != null) {
      debugPrint('All localization resources initialized successfully');

      // Vérifier que les fichiers contiennent des données valides
      _validateArbContent('English', enContent);
      _validateArbContent('French', frContent);
      _validateArbContent('Arabic', arContent);
    } else {
      debugPrint('Some localization resources failed to initialize');
    }
  } catch (e) {
    debugPrint('Error initializing localization resources: $e');
  }
}

/// Charge un fichier ARB en mémoire et retourne son contenu
Future<String?> _loadArbFile(String path) async {
  try {
    final String content = await rootBundle.loadString(path);
    debugPrint('Loaded ARB file: $path');
    debugPrint('Content length: ${content.length}');
    return content;
  } catch (e) {
    debugPrint('Error loading ARB file $path: $e');

    // Vérifier si le fichier existe
    final file = File(path);
    if (await file.exists()) {
      debugPrint('File exists but could not be loaded');
    } else {
      debugPrint('File does not exist');
    }
    return null;
  }
}

/// Valide le contenu d'un fichier ARB
void _validateArbContent(String language, String content) {
  try {
    final Map<String, dynamic> jsonData = json.decode(content);
    final int keysCount = jsonData.keys.length;
    final String locale = jsonData['@@locale'] ?? 'unknown';

    debugPrint('$language localization contains $keysCount keys with locale: $locale');

    // Vérifier quelques clés importantes
    final List<String> importantKeys = ['appTitle', 'settings', 'language', 'darkMode'];
    for (final key in importantKeys) {
      if (jsonData.containsKey(key)) {
        debugPrint('$language has key "$key": ${jsonData[key]}');
      } else {
        debugPrint('WARNING: $language is missing key "$key"');
      }
    }
  } catch (e) {
    debugPrint('Error validating $language ARB content: $e');
  }
}
