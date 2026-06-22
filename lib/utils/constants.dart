class AppConstants {
  // API
  static const String baseUrl =
      'https://asthma-guard.asmakhoudour.h-s.cloud/api';

  // Endpoints
  static const String registerEndpoint = '/register';
  static const String loginEndpoint = '/login';
  static const String logoutEndpoint = '/logout';
  static const String profileEndpoint = '/profile';
  static const String traitementsEndpoint = '/medications';
  static const String medicationsEndpoint = traitementsEndpoint;
  static const String triggersEndpoint = '/triggers';
  static const String symptomsEndpoint = '/symptoms';
  static const String symptomsByDayEndpoint = '/symptoms/by-day';
  static const String airQualitiesEndpoint = '/air-qualities';
  static const String airQualitiesByDayEndpoint = '/air-qualities/by-day';
  static const String riskScoreEndpoint = '/air-qualities/risk-score';


  static const String predictEndpoint = '/predict';                    // General prediction
  static const String longTermRiskEndpoint = '/predict/long-term';     // Model 1 - XGBoost
  static const String imminentCrisisEndpoint = '/predict/imminent';    // Model 2 - Causal-TFT
  static const String environmentalRiskEndpoint = '/predict/environmental'; // Model 3 - Fuzzy Logic

  // Combined prediction (recommended for dashboard)
  static const String combinedPredictionEndpoint = '/predict/combined';

  // Prediction History
  static const String predictionHistoryEndpoint = '/predictions/history';
  static const String predictionByDateEndpoint = '/predictions/by-date';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String languageKey = 'app_language';

  // Token d'authentification (sera mis à jour dynamiquement)
  static String? authToken;

// Medication Types
  static const List<String> medicationTypes = ['rescue', 'controller', 'other'];

  

  // Asthma Severity Options
  static const List<String> asthmaSeverityOptions = [
    'mild',
    'moderate',
    'severe'
  ];

  static const List<String> traitementFrequencies = [
    '1 fois/jour',
    '2 fois/jour',
    '3 fois/jour',
    '4 fois/jour',
  ];

  // Symptom Types
  static const List<String> symptomTypes = [
    'wheezing',
    'shortness_of_breath',
    'cough',
    'chest_tightness'
  ];

  // Pollutant Types
  static const List<String> pollutantTypes = [
    'pm25',
    'pm10',
    'o3',
    'no2',
    'so2',
    'co',
    'bc',
    'nh3'
  ];

  // Trigger Severity Levels
  static const List<String> triggerSeverityLevels = ['low', 'moderate', 'high'];
}
