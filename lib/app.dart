import 'package:asthmaguard2/screens/emergency/emergency_contact_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';
import 'package:asthmaguard2/screens/auth/login_screen.dart';
import 'package:asthmaguard2/screens/auth/register_screen.dart';
import 'package:asthmaguard2/screens/home/home_screen.dart';
import 'package:asthmaguard2/utils/theme.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:asthmaguard2/widgets/locale_builder.dart';
import 'package:asthmaguard2/utils/localization_debug.dart';
import 'package:asthmaguard2/utils/notification_navigation.dart';
import 'package:asthmaguard2/screens/watch/watch_connection_screen.dart';

class AsthmaGuardApp extends StatefulWidget {
  const AsthmaGuardApp({super.key});

  @override
  State<AsthmaGuardApp> createState() => _AsthmaGuardAppState();
}

class _AsthmaGuardAppState extends State<AsthmaGuardApp> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();

    // Ajouter un délai pour s'assurer que le contexte est disponible
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        // Vérifier les fichiers de localisation
        LocalizationDebugger.checkArbFiles(context);

        // Afficher des informations de débogage sur les localisations
        debugPrint('Supported locales: ${AppLocalizations.supportedLocales}');

        // Vérifier la locale actuelle
        final settingsProvider =
            Provider.of<SettingsProvider>(context, listen: false);
        debugPrint(
            'Current locale in app: ${settingsProvider.locale.languageCode}');
      }
    });
  }

  Future<void> _initializeApp() async {
    // Check authentication status
    if (mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.checkAuthStatus();
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        // Utiliser un widget qui surveille les changements de langue
        return LocaleBuilder(
          builder: (context) {
            return MaterialApp(
              title: 'AsthmaGuard',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: settingsProvider.themeMode,
              locale: settingsProvider.locale,
              navigatorKey: NotificationNavigation.instance.navigatorKey,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              // Pas besoin de configurer la direction du texte ici,
              // car elle est gérée par le LocaleBuilder
              // Définir les routes nommées
              routes: {
                '/home': (context) => const HomeScreen(),
                '/login': (context) => const LoginScreen(),
                '/register': (context) => const RegisterScreen(),
                '/watch-connection': (context) => const WatchConnectionScreen(),
                '/emergency-contact': (context) => const EmergencyContactScreen(),
              },
              home: Consumer<AuthProvider>(
                builder: (context, authProvider, _) {
                  switch (authProvider.status) {
                    case AuthStatus.authenticated:
                      return const HomeScreen();
                    case AuthStatus.unauthenticated:
                    case AuthStatus.error:
                      return const LoginScreen();
                    case AuthStatus.initial:
                    case AuthStatus.loading:
                      return const Scaffold(
                        body: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                  }
                },
              ),
            );
          },
        );
      },
    );
  }
}
