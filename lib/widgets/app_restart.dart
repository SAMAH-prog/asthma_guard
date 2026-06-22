import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';

/// Widget qui permet de redémarrer l'application en forçant une reconstruction complète
class AppRestart extends StatefulWidget {
  final Widget child;

  const AppRestart({
    super.key,
    required this.child,
  });

  /// Méthode statique pour redémarrer l'application depuis n'importe où
  static void restartApp(BuildContext context) {
    final state = context.findAncestorStateOfType<_AppRestartState>();
    if (state != null) {
      debugPrint('Restarting app...');
      state.restartApp();
    } else {
      debugPrint('Could not find AppRestart state');
    }
  }

  @override
  State<AppRestart> createState() => _AppRestartState();
}

class _AppRestartState extends State<AppRestart> {
  Key _key = UniqueKey();

  void restartApp() {
    // Forcer une reconstruction immédiate
    setState(() {
      debugPrint('Setting new key to force rebuild immediately');
      _key = UniqueKey();
    });

    // Utiliser un post-frame callback pour s'assurer que le setState est appelé
    // après que le frame actuel soit terminé
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        debugPrint('Setting new key to force rebuild after frame');
        setState(() {
          _key = UniqueKey();
        });

        // Forcer une reconstruction supplémentaire après un court délai
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            debugPrint('Setting new key to force rebuild after delay');
            setState(() {
              _key = UniqueKey();
            });
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building AppRestart with key: $_key');

    // Obtenir la locale actuelle
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: true);
    final locale = settingsProvider.locale;
    debugPrint('Current locale in AppRestart: ${locale.languageCode}');

    // Déterminer la direction du texte
    final isArabic = locale.languageCode == 'ar';
    final textDirection = isArabic ? TextDirection.rtl : TextDirection.ltr;

    return KeyedSubtree(
      key: _key,
      child: Directionality(
        textDirection: textDirection,
        child: widget.child,
      ),
    );
  }
}
