import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';

/// Widget qui surveille les changements de langue et reconstruit l'application entière si nécessaire
class LocaleBuilder extends StatefulWidget {
  final Widget Function(BuildContext context) builder;

  const LocaleBuilder({
    super.key,
    required this.builder,
  });

  @override
  State<LocaleBuilder> createState() => _LocaleBuilderState();
}

class _LocaleBuilderState extends State<LocaleBuilder> {
  // Clé unique pour forcer la reconstruction de l'arbre de widgets
  Key _key = UniqueKey();
  late Locale _currentLocale;

  @override
  void initState() {
    super.initState();
    // Initialiser la locale actuelle
    _currentLocale =
        Provider.of<SettingsProvider>(context, listen: false).locale;
    debugPrint(
        'LocaleBuilder initialized with locale: ${_currentLocale.languageCode}');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Vérifier si la langue a changé
    final newLocale =
        Provider.of<SettingsProvider>(context, listen: false).locale;
    if (_currentLocale.languageCode != newLocale.languageCode) {
      debugPrint(
          'Locale changed from ${_currentLocale.languageCode} to ${newLocale.languageCode}');
      _currentLocale = newLocale;
      // Forcer une reconstruction
      setState(() {
        _key = UniqueKey();
        debugPrint('Generated new key in didChangeDependencies: $_key');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        // Obtenir la locale actuelle
        final locale = settingsProvider.locale;

        // Vérifier si la locale a changé
        if (_currentLocale.languageCode != locale.languageCode) {
          debugPrint(
              'Locale changed in build from ${_currentLocale.languageCode} to ${locale.languageCode}');
          _currentLocale = locale;
          // Générer une nouvelle clé pour forcer la reconstruction
          _key = UniqueKey();
        }

        // Configurer la direction du texte en fonction de la langue
        final isArabic = locale.languageCode == 'ar';
        final textDirection = isArabic ? TextDirection.rtl : TextDirection.ltr;
        debugPrint(
            'Setting text direction: $textDirection for locale: ${locale.languageCode}');

        // Afficher des informations de débogage sur les localisations disponibles
        debugPrint('Supported locales: ${AppLocalizations.supportedLocales}');

        // Utiliser la clé pour forcer la reconstruction de l'arbre de widgets
        return KeyedSubtree(
          key: _key,
          child: Directionality(
            textDirection: textDirection,
            child: widget.builder(context),
          ),
        );
      },
    );
  }
}
