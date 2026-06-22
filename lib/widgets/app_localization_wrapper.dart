import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';
import 'package:asthmaguard2/utils/localization_helper.dart';

class AppLocalizationWrapper extends StatefulWidget {
  final Widget child;

  const AppLocalizationWrapper({
    super.key,
    required this.child,
  });

  @override
  State<AppLocalizationWrapper> createState() => _AppLocalizationWrapperState();
}

class _AppLocalizationWrapperState extends State<AppLocalizationWrapper> {
  final LocalizationHelper _localization = LocalizationHelper.instance;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeLocalization();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Vérifier si la langue a changé
    final settingsProvider = Provider.of<SettingsProvider>(context);
    if (_localization.currentLocale.languageCode != settingsProvider.locale.languageCode) {
      _updateLocalization(settingsProvider.locale);
    }
  }

  Future<void> _initializeLocalization() async {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    await _localization.init(settingsProvider.locale);
    setState(() {
      _isInitialized = true;
    });
  }

  Future<void> _updateLocalization(Locale locale) async {
    await _localization.changeLocale(locale);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return widget.child;
  }
}
