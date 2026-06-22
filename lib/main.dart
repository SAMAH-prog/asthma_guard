import 'package:asthmaguard2/providers/emergency_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:asthmaguard2/app.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/api/auth_api.dart';
import 'package:asthmaguard2/api/traitement_api.dart';
import 'package:asthmaguard2/api/trigger_api.dart';
import 'package:asthmaguard2/api/air_quality_api.dart';
import 'package:asthmaguard2/api/subscription_api.dart'; // ← new
import 'package:asthmaguard2/api/symptom_api.dart'; // ← new
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/providers/traitement_provider.dart';
import 'package:asthmaguard2/providers/trigger_provider.dart';
import 'package:asthmaguard2/providers/air_quality_provider.dart';
import 'package:asthmaguard2/providers/settings_provider.dart';
import 'package:asthmaguard2/providers/subscription_provider.dart'; // ← new
import 'package:asthmaguard2/providers/symptom_provider.dart'; // ← new
import 'package:asthmaguard2/services/openaq_api_service.dart';
import 'package:asthmaguard2/services/direct_notification_service.dart';
import 'package:asthmaguard2/services/prediction_service.dart';
import 'package:asthmaguard2/services/traitement_notification_service.dart';
import 'package:asthmaguard2/utils/constants.dart';
import 'package:asthmaguard2/widgets/app_restart.dart';
import 'package:asthmaguard2/utils/localization_initializer.dart';
import 'package:asthmaguard2/providers/smartwatch_provider.dart';
import 'package:asthmaguard2/providers/prediction_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize API client (single instance shared by all API classes)
  final apiClient = ApiClient(baseUrl: AppConstants.baseUrl);

  // Initialize API services
  final authApi = AuthApi(apiClient);
  final traitementApi = TraitementApi(apiClient);
  final triggerApi = TriggerApi(apiClient);
  final airQualityApi = AirQualityApi(apiClient);
  final subscriptionApi = SubscriptionApi(apiClient); // ← new
  final symptomApi = SymptomApi(apiClient); // ← new

  // Initialize OpenAQ API service
  final openAQApiService = OpenAQApiService();

  // Précharger les ressources de localisation
  await initializeLocalization();

  // Initialiser le service de notification
  final notificationService = DirectNotificationService();
  await notificationService.init();
  await TraitementNotificationService.instance.init();

  // Initialiser le service de prédiction
  final predictionService = PredictionService();

  runApp(
    MultiProvider(
      providers: [
        // ── Auth ────────────────────────────────────────────────────────────
        // Must be first: SubscriptionProvider reads the userId from AuthProvider
        // via ProxyProvider below.
        ChangeNotifierProvider(create: (_) => AuthProvider(authApi)),

        // ── Subscription ────────────────────────────────────────────────────
        // ProxyProvider keeps SubscriptionProvider in sync with AuthProvider:
        //   • When the user logs in  → fetchSubscription() is called automatically.
        //   • When the user logs out → clear() is called automatically.
        // This means no screen ever needs to manually trigger a fetch after login.
        //
        // SettingsProvider (theme / language) does NOT affect this provider;
        // ProxyProvider only re-runs when AuthProvider notifies, so theme toggles
        // and locale switches leave subscription state completely untouched.
        ChangeNotifierProxyProvider<AuthProvider, SubscriptionProvider>(
          create: (_) => SubscriptionProvider(subscriptionApi),
          update: (_, authProvider, subscriptionProvider) {
            final provider =
                subscriptionProvider ?? SubscriptionProvider(subscriptionApi);

            if (authProvider.isAuthenticated && authProvider.user?.id != null) {
              final userId = authProvider.user!.id.toString();
              // fetchSubscription is idempotent for the same userId — it skips
              // the network when data is already loaded, so theme / language
              // rebuilds that re-run this update callback are cost-free.
              provider.fetchSubscription(userId);
            } else {
              // User logged out or session expired → wipe subscription state.
              provider.clear();
            }

            return provider;
          },
        ),

        // ── Other providers (unchanged) ─────────────────────────────────────
        ChangeNotifierProvider(
            create: (_) => TraitementProvider(traitementApi)),
        ChangeNotifierProvider(create: (_) => TriggerProvider(triggerApi)),
        ChangeNotifierProvider(
            create: (_) => AirQualityProvider(
                  airQualityApi,
                  openAQApiService: openAQApiService,
                )),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => SmartwatchProvider()),

        ChangeNotifierProvider(create: (_) => PredictionProvider()),
        Provider<PredictionService>.value(value: predictionService),
        ChangeNotifierProvider(create: (_) => EmergencyProvider()),
        ChangeNotifierProvider(create: (_) => SymptomProvider(symptomApi)), // ← new
      ],
      child: AppRestart(
        child: const AsthmaGuardApp(),
      ),
    ),
  );
}