import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AsthmaGuard'**
  String get appTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AsthmaGuard'**
  String get welcomeMessage;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here\'s your health status today'**
  String get dashboardSubtitle;

  /// No description provided for @overallRisk.
  ///
  /// In en, this message translates to:
  /// **'Overall Risk'**
  String get overallRisk;

  /// No description provided for @risqueLongTerme.
  ///
  /// In en, this message translates to:
  /// **'Long-term Risk'**
  String get risqueLongTerme;

  /// No description provided for @criseImminente.
  ///
  /// In en, this message translates to:
  /// **'Imminent Crisis'**
  String get criseImminente;

  /// No description provided for @risqueEnvironnemental.
  ///
  /// In en, this message translates to:
  /// **'Environmental Risk'**
  String get risqueEnvironnemental;

  /// No description provided for @loggerUnSymptome.
  ///
  /// In en, this message translates to:
  /// **'Log a Symptom'**
  String get loggerUnSymptome;

  /// No description provided for @faible.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get faible;

  /// No description provided for @moyen.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get moyen;

  /// No description provided for @eleve.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get eleve;

  /// No description provided for @critique.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL'**
  String get critique;

  /// No description provided for @facteursPrincipaux.
  ///
  /// In en, this message translates to:
  /// **'Main factors'**
  String get facteursPrincipaux;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerTitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get userName;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @locationName.
  ///
  /// In en, this message translates to:
  /// **'Location Name'**
  String get locationName;

  /// No description provided for @asthmaSeverity.
  ///
  /// In en, this message translates to:
  /// **'Asthma Severity'**
  String get asthmaSeverity;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerButton;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @medications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get medications;

  /// No description provided for @addMedication.
  ///
  /// In en, this message translates to:
  /// **'Add Medication'**
  String get addMedication;

  /// No description provided for @editMedication.
  ///
  /// In en, this message translates to:
  /// **'Edit Medication'**
  String get editMedication;

  /// No description provided for @medicationName.
  ///
  /// In en, this message translates to:
  /// **'Medication Name'**
  String get medicationName;

  /// No description provided for @dosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get dosage;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @medicationType.
  ///
  /// In en, this message translates to:
  /// **'Medication Type'**
  String get medicationType;

  /// No description provided for @rescue.
  ///
  /// In en, this message translates to:
  /// **'Rescue'**
  String get rescue;

  /// No description provided for @controller.
  ///
  /// In en, this message translates to:
  /// **'Controller'**
  String get controller;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @triggers.
  ///
  /// In en, this message translates to:
  /// **'Triggers'**
  String get triggers;

  /// No description provided for @addTrigger.
  ///
  /// In en, this message translates to:
  /// **'Add Trigger'**
  String get addTrigger;

  /// No description provided for @editTrigger.
  ///
  /// In en, this message translates to:
  /// **'Edit Trigger'**
  String get editTrigger;

  /// No description provided for @pollutant.
  ///
  /// In en, this message translates to:
  /// **'Pollutant'**
  String get pollutant;

  /// No description provided for @threshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get threshold;

  /// No description provided for @severity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severity;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @moderate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get moderate;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @mild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get mild;

  /// No description provided for @severe.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get severe;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get symptoms;

  /// No description provided for @addSymptom.
  ///
  /// In en, this message translates to:
  /// **'Add Symptom'**
  String get addSymptom;

  /// No description provided for @symptomType.
  ///
  /// In en, this message translates to:
  /// **'Symptom Type'**
  String get symptomType;

  /// No description provided for @wheezing.
  ///
  /// In en, this message translates to:
  /// **'Wheezing'**
  String get wheezing;

  /// No description provided for @shortnessOfBreath.
  ///
  /// In en, this message translates to:
  /// **'Shortness of Breath'**
  String get shortnessOfBreath;

  /// No description provided for @cough.
  ///
  /// In en, this message translates to:
  /// **'Cough'**
  String get cough;

  /// No description provided for @chestTightness.
  ///
  /// In en, this message translates to:
  /// **'Chest Tightness'**
  String get chestTightness;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @reportedAt.
  ///
  /// In en, this message translates to:
  /// **'Reported At'**
  String get reportedAt;

  /// No description provided for @airQuality.
  ///
  /// In en, this message translates to:
  /// **'Air Quality'**
  String get airQuality;

  /// No description provided for @airQualityIndex.
  ///
  /// In en, this message translates to:
  /// **'Air Quality Index'**
  String get airQualityIndex;

  /// No description provided for @riskScore.
  ///
  /// In en, this message translates to:
  /// **'Risk Score'**
  String get riskScore;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @parameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get parameters;

  /// No description provided for @pm25.
  ///
  /// In en, this message translates to:
  /// **'PM2.5'**
  String get pm25;

  /// No description provided for @pm10.
  ///
  /// In en, this message translates to:
  /// **'PM10'**
  String get pm10;

  /// No description provided for @o3.
  ///
  /// In en, this message translates to:
  /// **'Ozone (O₃)'**
  String get o3;

  /// No description provided for @no2.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen Dioxide (NO₂)'**
  String get no2;

  /// No description provided for @so2.
  ///
  /// In en, this message translates to:
  /// **'Sulfur Dioxide (SO₂)'**
  String get so2;

  /// No description provided for @co.
  ///
  /// In en, this message translates to:
  /// **'Carbon Monoxide (CO)'**
  String get co;

  /// No description provided for @bc.
  ///
  /// In en, this message translates to:
  /// **'Black Carbon (BC)'**
  String get bc;

  /// No description provided for @nh3.
  ///
  /// In en, this message translates to:
  /// **'Ammonia (NH₃)'**
  String get nh3;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notification;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @airQualityReminders.
  ///
  /// In en, this message translates to:
  /// **'Air Quality Reminders'**
  String get airQualityReminders;

  /// No description provided for @notificationTime.
  ///
  /// In en, this message translates to:
  /// **'Notification Time'**
  String get notificationTime;

  /// No description provided for @notificationFrequency.
  ///
  /// In en, this message translates to:
  /// **'Notification Frequency'**
  String get notificationFrequency;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @twiceDaily.
  ///
  /// In en, this message translates to:
  /// **'Twice Daily'**
  String get twiceDaily;

  /// No description provided for @hourly.
  ///
  /// In en, this message translates to:
  /// **'Hourly'**
  String get hourly;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTime;

  /// No description provided for @notificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Notification Permission'**
  String get notificationPermission;

  /// No description provided for @notificationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission is required to send notifications'**
  String get notificationPermissionRequired;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow Notifications'**
  String get allowNotifications;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Please enable it in your device settings.'**
  String get notificationPermissionDenied;

  /// No description provided for @airQualityCheckReminder.
  ///
  /// In en, this message translates to:
  /// **'Air Quality Check Reminder'**
  String get airQualityCheckReminder;

  /// No description provided for @timeToCheckAirQuality.
  ///
  /// In en, this message translates to:
  /// **'Time to check today\'s air quality for better asthma management.'**
  String get timeToCheckAirQuality;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorOccurred;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @noMedications.
  ///
  /// In en, this message translates to:
  /// **'No medications added yet'**
  String get noMedications;

  /// No description provided for @noTriggers.
  ///
  /// In en, this message translates to:
  /// **'No triggers added yet'**
  String get noTriggers;

  /// No description provided for @noSymptoms.
  ///
  /// In en, this message translates to:
  /// **'No symptoms recorded yet'**
  String get noSymptoms;

  /// No description provided for @noAirQualityData.
  ///
  /// In en, this message translates to:
  /// **'No air quality data available'**
  String get noAirQualityData;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get lastWeek;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get lastMonth;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @riskLevel.
  ///
  /// In en, this message translates to:
  /// **'Risk Level'**
  String get riskLevel;

  /// No description provided for @safe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get safe;

  /// No description provided for @caution.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get caution;

  /// No description provided for @danger.
  ///
  /// In en, this message translates to:
  /// **'Danger'**
  String get danger;

  /// No description provided for @extreme.
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get extreme;

  /// No description provided for @takenAt.
  ///
  /// In en, this message translates to:
  /// **'Taken At'**
  String get takenAt;

  /// No description provided for @medicationLog.
  ///
  /// In en, this message translates to:
  /// **'Medication Log'**
  String get medicationLog;

  /// No description provided for @addMedicationLog.
  ///
  /// In en, this message translates to:
  /// **'Add Medication Log'**
  String get addMedicationLog;

  /// No description provided for @selectMedication.
  ///
  /// In en, this message translates to:
  /// **'Select Medication'**
  String get selectMedication;

  /// No description provided for @selectSymptom.
  ///
  /// In en, this message translates to:
  /// **'Select Symptom'**
  String get selectSymptom;

  /// No description provided for @selectPollutant.
  ///
  /// In en, this message translates to:
  /// **'Select Pollutant'**
  String get selectPollutant;

  /// No description provided for @selectSeverity.
  ///
  /// In en, this message translates to:
  /// **'Select Severity'**
  String get selectSeverity;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get selectType;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get invalidPassword;

  /// No description provided for @invalidLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude must be between -90 and 90'**
  String get invalidLatitude;

  /// No description provided for @invalidLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude must be between -180 and 180'**
  String get invalidLongitude;

  /// No description provided for @invalidThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold must be at least 0'**
  String get invalidThreshold;

  /// No description provided for @invalidSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity must be between 1 and 10'**
  String get invalidSeverity;

  /// No description provided for @successfulLogin.
  ///
  /// In en, this message translates to:
  /// **'Login successful'**
  String get successfulLogin;

  /// No description provided for @successfulRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get successfulRegistration;

  /// No description provided for @successfulLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout successful'**
  String get successfulLogout;

  /// No description provided for @successfulProfileUpdate.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get successfulProfileUpdate;

  /// No description provided for @successfulMedicationAdd.
  ///
  /// In en, this message translates to:
  /// **'Medication added successfully'**
  String get successfulMedicationAdd;

  /// No description provided for @successfulMedicationUpdate.
  ///
  /// In en, this message translates to:
  /// **'Medication updated successfully'**
  String get successfulMedicationUpdate;

  /// No description provided for @successfulMedicationDelete.
  ///
  /// In en, this message translates to:
  /// **'Medication deleted successfully'**
  String get successfulMedicationDelete;

  /// No description provided for @successfulTriggerAdd.
  ///
  /// In en, this message translates to:
  /// **'Trigger added successfully'**
  String get successfulTriggerAdd;

  /// No description provided for @successfulTriggerUpdate.
  ///
  /// In en, this message translates to:
  /// **'Trigger updated successfully'**
  String get successfulTriggerUpdate;

  /// No description provided for @successfulTriggerDelete.
  ///
  /// In en, this message translates to:
  /// **'Trigger deleted successfully'**
  String get successfulTriggerDelete;

  /// No description provided for @successfulSymptomAdd.
  ///
  /// In en, this message translates to:
  /// **'Symptom added successfully'**
  String get successfulSymptomAdd;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this?'**
  String get confirmDelete;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @asthmaStatusToday.
  ///
  /// In en, this message translates to:
  /// **'Here\'s your asthma status for today'**
  String get asthmaStatusToday;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @addSymptomAction.
  ///
  /// In en, this message translates to:
  /// **'Add Symptom'**
  String get addSymptomAction;

  /// No description provided for @logMedicationAction.
  ///
  /// In en, this message translates to:
  /// **'Log Medication'**
  String get logMedicationAction;

  /// No description provided for @checkAirQualityAction.
  ///
  /// In en, this message translates to:
  /// **'Check Air Quality'**
  String get checkAirQualityAction;

  /// No description provided for @manageTriggersAction.
  ///
  /// In en, this message translates to:
  /// **'Manage Triggers'**
  String get manageTriggersAction;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @locationInformation.
  ///
  /// In en, this message translates to:
  /// **'Location Information'**
  String get locationInformation;

  /// No description provided for @accountActions.
  ///
  /// In en, this message translates to:
  /// **'Account Actions'**
  String get accountActions;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @failedToUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get failedToUpdateProfile;

  /// No description provided for @enterYourUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get enterYourUsername;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @enterLocationName.
  ///
  /// In en, this message translates to:
  /// **'Enter location name'**
  String get enterLocationName;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'An unknown error occurred'**
  String get unknownError;

  /// No description provided for @myMedications.
  ///
  /// In en, this message translates to:
  /// **'My Medications'**
  String get myMedications;

  /// No description provided for @noMedicationsYet.
  ///
  /// In en, this message translates to:
  /// **'No medications added yet'**
  String get noMedicationsYet;

  /// No description provided for @tapToAddMedication.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button to add your first medication'**
  String get tapToAddMedication;

  /// No description provided for @rescueMedication.
  ///
  /// In en, this message translates to:
  /// **'Rescue Medication'**
  String get rescueMedication;

  /// No description provided for @controllerMedication.
  ///
  /// In en, this message translates to:
  /// **'Controller Medication'**
  String get controllerMedication;

  /// No description provided for @otherMedication.
  ///
  /// In en, this message translates to:
  /// **'Other Medication'**
  String get otherMedication;

  /// No description provided for @deleteMedication.
  ///
  /// In en, this message translates to:
  /// **'Delete Medication'**
  String get deleteMedication;

  /// No description provided for @confirmDeleteMedication.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String confirmDeleteMedication(String name);

  /// No description provided for @medicationDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Medication deleted successfully'**
  String get medicationDeletedSuccessfully;

  /// No description provided for @failedToDeleteMedication.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete medication'**
  String get failedToDeleteMedication;

  /// No description provided for @mySymptoms.
  ///
  /// In en, this message translates to:
  /// **'My Symptoms'**
  String get mySymptoms;

  /// No description provided for @noSymptomsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No symptoms recorded'**
  String get noSymptomsRecorded;

  /// No description provided for @tapThePlusButton.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button to record a symptom'**
  String get tapThePlusButton;

  /// No description provided for @noSymptomsRecordedOnThisDay.
  ///
  /// In en, this message translates to:
  /// **'No symptoms were recorded on this day'**
  String get noSymptomsRecordedOnThisDay;

  /// No description provided for @loadingSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Loading symptoms...'**
  String get loadingSymptoms;

  /// No description provided for @errorLoadingSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Error loading symptoms'**
  String get errorLoadingSymptoms;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @myTriggers.
  ///
  /// In en, this message translates to:
  /// **'My Triggers'**
  String get myTriggers;

  /// No description provided for @noTriggersAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No triggers added yet'**
  String get noTriggersAddedYet;

  /// No description provided for @tapThePlusButtonToAddTrigger.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button to add your first trigger'**
  String get tapThePlusButtonToAddTrigger;

  /// No description provided for @triggersHelpUs.
  ///
  /// In en, this message translates to:
  /// **'Triggers help us monitor environmental factors that may affect your asthma.'**
  String get triggersHelpUs;

  /// No description provided for @loadingAirQualityData.
  ///
  /// In en, this message translates to:
  /// **'Loading air quality data...'**
  String get loadingAirQualityData;

  /// No description provided for @predictionNotes.
  ///
  /// In en, this message translates to:
  /// **'Prediction Notes:'**
  String get predictionNotes;

  /// No description provided for @generatedFromMobileApp.
  ///
  /// In en, this message translates to:
  /// **'Generated from mobile app'**
  String get generatedFromMobileApp;

  /// No description provided for @airQualityParameters.
  ///
  /// In en, this message translates to:
  /// **'Air Quality Parameters'**
  String get airQualityParameters;

  /// No description provided for @openaqAirQuality.
  ///
  /// In en, this message translates to:
  /// **'OpenAQ Air Quality'**
  String get openaqAirQuality;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search Location'**
  String get searchLocation;

  /// No description provided for @enterCityOrLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter city or location name'**
  String get enterCityOrLocation;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current Location'**
  String get useCurrentLocation;

  /// No description provided for @dataSource.
  ///
  /// In en, this message translates to:
  /// **'Data Source'**
  String get dataSource;

  /// No description provided for @poweredByOpenAQ.
  ///
  /// In en, this message translates to:
  /// **'Powered by OpenAQ'**
  String get poweredByOpenAQ;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @errorSearching.
  ///
  /// In en, this message translates to:
  /// **'Error searching'**
  String get errorSearching;

  /// No description provided for @errorGettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Error getting location'**
  String get errorGettingLocation;

  /// No description provided for @updateMedicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Update your medication details'**
  String get updateMedicationDetails;

  /// No description provided for @medicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Medication Details'**
  String get medicationDetails;

  /// No description provided for @enterMedicationName.
  ///
  /// In en, this message translates to:
  /// **'Enter medication name'**
  String get enterMedicationName;

  /// No description provided for @dosageHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 2 puffs, 10mg, etc.'**
  String get dosageHint;

  /// No description provided for @frequencyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Twice daily, Every 6 hours, etc.'**
  String get frequencyHint;

  /// No description provided for @noChangesToSave.
  ///
  /// In en, this message translates to:
  /// **'No changes to save'**
  String get noChangesToSave;

  /// No description provided for @medicationUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Medication updated successfully'**
  String get medicationUpdatedSuccessfully;

  /// No description provided for @failedToUpdateMedication.
  ///
  /// In en, this message translates to:
  /// **'Failed to update medication'**
  String get failedToUpdateMedication;

  /// No description provided for @editMedicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit medication details'**
  String get editMedicationDetails;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @saveLocation.
  ///
  /// In en, this message translates to:
  /// **'Save Location'**
  String get saveLocation;

  /// No description provided for @saveAndUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Save and Update Profile'**
  String get saveAndUpdateProfile;

  /// No description provided for @detectMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Detect My Location'**
  String get detectMyLocation;

  /// No description provided for @detectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Detected Location:'**
  String get detectedLocation;

  /// No description provided for @saveLocationOnly.
  ///
  /// In en, this message translates to:
  /// **'Save Location Only'**
  String get saveLocationOnly;

  /// No description provided for @saveAndUpdateProfileDirectly.
  ///
  /// In en, this message translates to:
  /// **'Save and Update Profile Directly'**
  String get saveAndUpdateProfileDirectly;

  /// No description provided for @locationUpdateProfileExplanation.
  ///
  /// In en, this message translates to:
  /// **'This will save the location and update your profile immediately'**
  String get locationUpdateProfileExplanation;

  /// No description provided for @treatmentSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure Treatment'**
  String get treatmentSettingsTitle;

  /// No description provided for @editTreatmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Treatment'**
  String get editTreatmentTitle;

  /// No description provided for @editTreatment.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editTreatment;

  /// No description provided for @treatmentListTitle.
  ///
  /// In en, this message translates to:
  /// **'Treatments'**
  String get treatmentListTitle;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @enterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity'**
  String get enterQuantity;

  /// No description provided for @invalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get invalidQuantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @unitMg.
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get unitMg;

  /// No description provided for @unitPuffs.
  ///
  /// In en, this message translates to:
  /// **'puffs'**
  String get unitPuffs;

  /// No description provided for @treatmentDurationDays.
  ///
  /// In en, this message translates to:
  /// **'Treatment duration (days)'**
  String get treatmentDurationDays;

  /// No description provided for @enterValidDuration.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid duration'**
  String get enterValidDuration;

  /// No description provided for @treatmentDurationMustBeGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Treatment duration must be greater than 0'**
  String get treatmentDurationMustBeGreaterThanZero;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @intakeTime.
  ///
  /// In en, this message translates to:
  /// **'Intake Time'**
  String get intakeTime;

  /// No description provided for @frequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequencyLabel;

  /// No description provided for @frequencyOnceDaily.
  ///
  /// In en, this message translates to:
  /// **'Once daily'**
  String get frequencyOnceDaily;

  /// No description provided for @frequencyTwiceDaily.
  ///
  /// In en, this message translates to:
  /// **'Twice daily'**
  String get frequencyTwiceDaily;

  /// No description provided for @frequencyThriceDaily.
  ///
  /// In en, this message translates to:
  /// **'Three times daily'**
  String get frequencyThriceDaily;

  /// No description provided for @frequencyFourTimesDaily.
  ///
  /// In en, this message translates to:
  /// **'Four times daily'**
  String get frequencyFourTimesDaily;

  /// No description provided for @optionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Optional notes'**
  String get optionalNotes;

  /// No description provided for @addReminderOrComment.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder or comment'**
  String get addReminderOrComment;

  /// No description provided for @enableReminders.
  ///
  /// In en, this message translates to:
  /// **'Enable reminders'**
  String get enableReminders;

  /// No description provided for @receiveNotificationAtScheduledTime.
  ///
  /// In en, this message translates to:
  /// **'Receive a notification at the scheduled time'**
  String get receiveNotificationAtScheduledTime;

  /// No description provided for @addTreatment.
  ///
  /// In en, this message translates to:
  /// **'Add treatment'**
  String get addTreatment;

  /// No description provided for @successfulTreatmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Treatment added successfully'**
  String get successfulTreatmentAdd;

  /// No description provided for @unableToAddTreatment.
  ///
  /// In en, this message translates to:
  /// **'Unable to add treatment'**
  String get unableToAddTreatment;

  /// No description provided for @successfulTreatmentUpdate.
  ///
  /// In en, this message translates to:
  /// **'Treatment updated successfully'**
  String get successfulTreatmentUpdate;

  /// No description provided for @unableToUpdateTreatment.
  ///
  /// In en, this message translates to:
  /// **'Unable to update treatment'**
  String get unableToUpdateTreatment;

  /// No description provided for @noTreatmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No treatments yet'**
  String get noTreatmentsYet;

  /// No description provided for @tapPlusToAddTreatment.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a predefined treatment.'**
  String get tapPlusToAddTreatment;

  /// No description provided for @posology.
  ///
  /// In en, this message translates to:
  /// **'Posology'**
  String get posology;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @activeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Active notifications'**
  String get activeNotifications;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications disabled'**
  String get notificationsDisabled;

  /// No description provided for @notificationsEnabledForTreatment.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled for {name}'**
  String notificationsEnabledForTreatment(String name);

  /// No description provided for @notificationsDisabledForTreatment.
  ///
  /// In en, this message translates to:
  /// **'Notifications disabled for {name}'**
  String notificationsDisabledForTreatment(String name);

  /// No description provided for @notificationStateUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to update notification state'**
  String get notificationStateUpdateFailed;

  /// No description provided for @deleteTreatmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Treatment'**
  String get deleteTreatmentTitle;

  /// No description provided for @confirmDeleteTreatment.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String confirmDeleteTreatment(String name);

  /// No description provided for @successfulTreatmentDelete.
  ///
  /// In en, this message translates to:
  /// **'Treatment deleted successfully'**
  String get successfulTreatmentDelete;

  /// No description provided for @unableToDeleteTreatment.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete treatment'**
  String get unableToDeleteTreatment;

  /// No description provided for @exampleNumber.
  ///
  /// In en, this message translates to:
  /// **'Ex. {number}'**
  String exampleNumber(String number);

  /// No description provided for @asthmaSymptomPrediction.
  ///
  /// In en, this message translates to:
  /// **'Asthma Symptom Prediction'**
  String get asthmaSymptomPrediction;

  /// No description provided for @enterEnvironmentalFactors.
  ///
  /// In en, this message translates to:
  /// **'Enter environmental factors to generate a prediction of potential asthma symptoms'**
  String get enterEnvironmentalFactors;

  /// No description provided for @generatePrediction.
  ///
  /// In en, this message translates to:
  /// **'Generate Prediction'**
  String get generatePrediction;

  /// No description provided for @predictionResults.
  ///
  /// In en, this message translates to:
  /// **'Prediction Results'**
  String get predictionResults;

  /// No description provided for @probabilityOfSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Probability of Symptoms'**
  String get probabilityOfSymptoms;

  /// No description provided for @predictedSymptomType.
  ///
  /// In en, this message translates to:
  /// **'Predicted Symptom Type'**
  String get predictedSymptomType;

  /// No description provided for @newPrediction.
  ///
  /// In en, this message translates to:
  /// **'New Prediction'**
  String get newPrediction;

  /// No description provided for @environmentalFactors.
  ///
  /// In en, this message translates to:
  /// **'Environmental Factors'**
  String get environmentalFactors;

  /// No description provided for @knownTriggers.
  ///
  /// In en, this message translates to:
  /// **'Known Triggers'**
  String get knownTriggers;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidAge.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid age (0-120)'**
  String get invalidAge;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid value'**
  String get invalidValue;

  /// No description provided for @valueTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Value is too high'**
  String get valueTooHigh;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @coughing.
  ///
  /// In en, this message translates to:
  /// **'Coughing'**
  String get coughing;

  /// No description provided for @selectTreatmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a Treatment'**
  String get selectTreatmentTitle;

  /// No description provided for @searchTreatmentHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a treatment...'**
  String get searchTreatmentHint;

  /// No description provided for @noTreatmentsFound.
  ///
  /// In en, this message translates to:
  /// **'No treatments found'**
  String get noTreatmentsFound;

  /// No description provided for @tryAnotherSearch.
  ///
  /// In en, this message translates to:
  /// **'Try another search terms'**
  String get tryAnotherSearch;

  /// No description provided for @timesPerDay.
  ///
  /// In en, this message translates to:
  /// **'times/day'**
  String get timesPerDay;

  /// No description provided for @onceADay.
  ///
  /// In en, this message translates to:
  /// **'Once a day'**
  String get onceADay;

  /// No description provided for @twiceADay.
  ///
  /// In en, this message translates to:
  /// **'Twice a day'**
  String get twiceADay;

  /// No description provided for @highRiskWarning.
  ///
  /// In en, this message translates to:
  /// **'High risk of experiencing asthma symptoms. Consider taking preventive measures and have rescue medication ready.'**
  String get highRiskWarning;

  /// No description provided for @mediumRiskWarning.
  ///
  /// In en, this message translates to:
  /// **'Moderate risk of experiencing asthma symptoms. Monitor your condition and be prepared.'**
  String get mediumRiskWarning;

  /// No description provided for @predictionHistory.
  ///
  /// In en, this message translates to:
  /// **'Prediction History'**
  String get predictionHistory;

  /// No description provided for @noPredictionHistory.
  ///
  /// In en, this message translates to:
  /// **'No prediction history available yet.'**
  String get noPredictionHistory;

  /// No description provided for @predictionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get predictionDate;

  /// No description provided for @predictionType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get predictionType;

  /// No description provided for @predictionResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get predictionResult;

  /// No description provided for @predictionRisk.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get predictionRisk;

  /// No description provided for @predictionTitle.
  ///
  /// In en, this message translates to:
  /// **'Prediction'**
  String get predictionTitle;

  /// No description provided for @longTerm.
  ///
  /// In en, this message translates to:
  /// **'Long Term'**
  String get longTerm;

  /// No description provided for @shortTerm.
  ///
  /// In en, this message translates to:
  /// **'Short Term'**
  String get shortTerm;

  /// No description provided for @environmental.
  ///
  /// In en, this message translates to:
  /// **'Environmental'**
  String get environmental;

  /// No description provided for @monthlyTrend.
  ///
  /// In en, this message translates to:
  /// **'Monthly Trend'**
  String get monthlyTrend;

  /// No description provided for @monthlyTrendStable.
  ///
  /// In en, this message translates to:
  /// **'Stable trend'**
  String get monthlyTrendStable;

  /// No description provided for @seasonalForecast.
  ///
  /// In en, this message translates to:
  /// **'Seasonal Forecast'**
  String get seasonalForecast;

  /// No description provided for @pollenAlert.
  ///
  /// In en, this message translates to:
  /// **'Pollen Alert'**
  String get pollenAlert;

  /// No description provided for @riskDescriptionModerate.
  ///
  /// In en, this message translates to:
  /// **'Risk is currently moderate.'**
  String get riskDescriptionModerate;

  /// No description provided for @prediction24h.
  ///
  /// In en, this message translates to:
  /// **'24h Prediction'**
  String get prediction24h;

  /// No description provided for @riskSymptomLow.
  ///
  /// In en, this message translates to:
  /// **'Low symptom risk'**
  String get riskSymptomLow;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @morningStatus.
  ///
  /// In en, this message translates to:
  /// **'Morning status'**
  String get morningStatus;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @eveningStatus.
  ///
  /// In en, this message translates to:
  /// **'Evening status'**
  String get eveningStatus;

  /// No description provided for @currentRiskFactors.
  ///
  /// In en, this message translates to:
  /// **'Current Risk Factors'**
  String get currentRiskFactors;

  /// No description provided for @airQualityAQI.
  ///
  /// In en, this message translates to:
  /// **'Air Quality (AQI)'**
  String get airQualityAQI;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @pollenGramineae.
  ///
  /// In en, this message translates to:
  /// **'Pollen (Gramineae)'**
  String get pollenGramineae;

  /// No description provided for @alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert;

  /// No description provided for @dustPM10.
  ///
  /// In en, this message translates to:
  /// **'Dust (PM10)'**
  String get dustPM10;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @smartwatchConnection.
  ///
  /// In en, this message translates to:
  /// **'Connect my smartwatch'**
  String get smartwatchConnection;

  /// No description provided for @authorizeHealthData.
  ///
  /// In en, this message translates to:
  /// **'Authorize access to health data from your smartwatch/wearable device to power the prediction models.'**
  String get authorizeHealthData;

  /// No description provided for @connectSmartwatch.
  ///
  /// In en, this message translates to:
  /// **'Connect Smartwatch'**
  String get connectSmartwatch;

  /// No description provided for @refreshData.
  ///
  /// In en, this message translates to:
  /// **'Refresh Data'**
  String get refreshData;

  /// No description provided for @watchNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Watch not connected'**
  String get watchNotConnected;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @watchConnected.
  ///
  /// In en, this message translates to:
  /// **'Watch connected and synced'**
  String get watchConnected;

  /// No description provided for @watchDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Watch disconnected'**
  String get watchDisconnected;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Error connecting to smartwatch'**
  String get connectionError;

  /// No description provided for @dataSummary.
  ///
  /// In en, this message translates to:
  /// **'Data Summary'**
  String get dataSummary;

  /// No description provided for @avgHeartRate1h.
  ///
  /// In en, this message translates to:
  /// **'Avg Heart Rate (1h)'**
  String get avgHeartRate1h;

  /// No description provided for @heartRateVariability.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate Variability'**
  String get heartRateVariability;

  /// No description provided for @bloodOxygen.
  ///
  /// In en, this message translates to:
  /// **'Blood Oxygen (SpO₂)'**
  String get bloodOxygen;

  /// No description provided for @nocturnalAwakenings.
  ///
  /// In en, this message translates to:
  /// **'Nocturnal Awakenings'**
  String get nocturnalAwakenings;

  /// No description provided for @steps30min.
  ///
  /// In en, this message translates to:
  /// **'Steps (30 min)'**
  String get steps30min;

  /// No description provided for @stressLevel.
  ///
  /// In en, this message translates to:
  /// **'Stress Level (0-100)'**
  String get stressLevel;

  /// No description provided for @sleepDuration.
  ///
  /// In en, this message translates to:
  /// **'Sleep Duration (min)'**
  String get sleepDuration;

  /// No description provided for @activeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Active Minutes'**
  String get activeMinutes;

  /// No description provided for @appleWatch.
  ///
  /// In en, this message translates to:
  /// **'Apple Watch'**
  String get appleWatch;

  /// No description provided for @samsungGalaxyWatch.
  ///
  /// In en, this message translates to:
  /// **'Samsung Galaxy Watch'**
  String get samsungGalaxyWatch;

  /// No description provided for @huaweiWatch.
  ///
  /// In en, this message translates to:
  /// **'Huawei Watch'**
  String get huaweiWatch;

  /// No description provided for @wearOS.
  ///
  /// In en, this message translates to:
  /// **'Wear OS'**
  String get wearOS;

  /// Label for the treatments navigation item
  ///
  /// In en, this message translates to:
  /// **'Treatments'**
  String get traitements;

  /// No description provided for @addTreatmentAction.
  ///
  /// In en, this message translates to:
  /// **'Add Treatment'**
  String get addTreatmentAction;

  /// No description provided for @medDescSalbutamol.
  ///
  /// In en, this message translates to:
  /// **'Fast-acting bronchodilator for rapid asthma relief.'**
  String get medDescSalbutamol;

  /// No description provided for @medDescIpratropium.
  ///
  /// In en, this message translates to:
  /// **'Anticholinergic bronchodilator to open airways.'**
  String get medDescIpratropium;

  /// No description provided for @medDescBudesonide.
  ///
  /// In en, this message translates to:
  /// **'Corticosteroid preventer to reduce airway inflammation.'**
  String get medDescBudesonide;

  /// No description provided for @medDescFluticasone.
  ///
  /// In en, this message translates to:
  /// **'Long-term preventative steroid inhaler.'**
  String get medDescFluticasone;

  /// No description provided for @medDescFormoterol.
  ///
  /// In en, this message translates to:
  /// **'Long-acting bronchodilator used with a preventer.'**
  String get medDescFormoterol;

  /// No description provided for @medDescMontelukast.
  ///
  /// In en, this message translates to:
  /// **'Daily oral leukotriene receptor antagonist.'**
  String get medDescMontelukast;

  /// No description provided for @medDescPrednisone.
  ///
  /// In en, this message translates to:
  /// **'Oral corticosteroid for severe asthma flare-ups.'**
  String get medDescPrednisone;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get premiumBadge;

  /// No description provided for @upgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get upgradeToPro;

  /// No description provided for @upgradeToProSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock AI predictions & full history'**
  String get upgradeToProSubtitle;

  /// No description provided for @upgradeToProCta.
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get upgradeToProCta;

  /// No description provided for @premiumFeaturePrediction.
  ///
  /// In en, this message translates to:
  /// **'Predictive Analyses'**
  String get premiumFeaturePrediction;

  /// No description provided for @premiumFeatureHistory.
  ///
  /// In en, this message translates to:
  /// **'Prediction History'**
  String get premiumFeatureHistory;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock AsthmaGuard Pro'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI-powered predictions. Stay one step ahead of your asthma.'**
  String get paywallSubtitle;

  /// No description provided for @paywallFeature1.
  ///
  /// In en, this message translates to:
  /// **'24-hour symptom risk predictions'**
  String get paywallFeature1;

  /// No description provided for @paywallFeature2.
  ///
  /// In en, this message translates to:
  /// **'Monthly & seasonal trend analysis'**
  String get paywallFeature2;

  /// No description provided for @paywallFeature3.
  ///
  /// In en, this message translates to:
  /// **'Environmental alerts (pollen, air quality)'**
  String get paywallFeature3;

  /// No description provided for @paywallFeature4.
  ///
  /// In en, this message translates to:
  /// **'Full prediction history & reports'**
  String get paywallFeature4;

  /// No description provided for @paywallMonthlyPrice.
  ///
  /// In en, this message translates to:
  /// **'500 DA / month'**
  String get paywallMonthlyPrice;

  /// No description provided for @paywallYearlyPrice.
  ///
  /// In en, this message translates to:
  /// **'4 500 DA / year'**
  String get paywallYearlyPrice;

  /// No description provided for @paywallMonthlyBadge.
  ///
  /// In en, this message translates to:
  /// **'1-Month Free Trial'**
  String get paywallMonthlyBadge;

  /// No description provided for @paywallYearlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Save 25%'**
  String get paywallYearlyBadge;

  /// No description provided for @paywallMostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get paywallMostPopular;

  /// No description provided for @paywallCta.
  ///
  /// In en, this message translates to:
  /// **'Start my free trial'**
  String get paywallCta;

  /// No description provided for @paywallCtaYearly.
  ///
  /// In en, this message translates to:
  /// **'Subscribe yearly'**
  String get paywallCtaYearly;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get paywallRestore;

  /// No description provided for @paywallTerms.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime. Secure Algerian payment via'**
  String get paywallTerms;

  /// No description provided for @paywallMonthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallMonthlyLabel;

  /// No description provided for @paywallYearlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get paywallYearlyLabel;

  /// No description provided for @paywallThenPrice.
  ///
  /// In en, this message translates to:
  /// **'then {price} / month'**
  String paywallThenPrice(Object price);

  /// No description provided for @emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact'**
  String get emergencyContact;

  /// No description provided for @emergencyContactDescription.
  ///
  /// In en, this message translates to:
  /// **'This contact will receive SMS alerts when a critical asthma risk is detected.'**
  String get emergencyContactDescription;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Contact Name'**
  String get contactName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @enterContactName.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get enterContactName;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'+212 6XX XXX XXX'**
  String get enterPhoneNumber;

  /// No description provided for @saveContact.
  ///
  /// In en, this message translates to:
  /// **'Save Emergency Contact'**
  String get saveContact;

  /// No description provided for @updateContact.
  ///
  /// In en, this message translates to:
  /// **'Update Contact'**
  String get updateContact;

  /// No description provided for @deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact'**
  String get deleteContact;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number format'**
  String get invalidPhone;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @successfulSave.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact saved successfully'**
  String get successfulSave;

  /// No description provided for @successfulDelete.
  ///
  /// In en, this message translates to:
  /// **'Contact deleted successfully'**
  String get successfulDelete;

  /// No description provided for @confirmDeleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete this emergency contact?'**
  String get confirmDeleteContact;

  /// No description provided for @emergencyNote.
  ///
  /// In en, this message translates to:
  /// **'Note: SMS will be sent using your mobile carrier. Standard charges may apply.'**
  String get emergencyNote;

  /// No description provided for @criticalRiskDetected.
  ///
  /// In en, this message translates to:
  /// **'Critical Risk Detected'**
  String get criticalRiskDetected;

  /// No description provided for @emergencySmsSent.
  ///
  /// In en, this message translates to:
  /// **'Emergency SMS sent successfully'**
  String get emergencySmsSent;

  /// No description provided for @emergencySmsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send emergency SMS'**
  String get emergencySmsFailed;

  /// No description provided for @noEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'No emergency contact set'**
  String get noEmergencyContact;

  /// No description provided for @addEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Add Emergency Contact'**
  String get addEmergencyContact;

  /// Title for medical record screen
  ///
  /// In en, this message translates to:
  /// **'Medical Record'**
  String get medicalRecord;

  /// Section title for asthma attacks
  ///
  /// In en, this message translates to:
  /// **'Asthma Attacks'**
  String get asthmaAttacks;

  /// Asthma Control Test questionnaire
  ///
  /// In en, this message translates to:
  /// **'ACT Questionnaire'**
  String get actQuestionnaire;

  /// Bronchodilator usage tracking
  ///
  /// In en, this message translates to:
  /// **'Bronchodilator Usage'**
  String get bronchodilatorUsage;

  /// GINA asthma severity classification title
  ///
  /// In en, this message translates to:
  /// **'GINA Severity'**
  String get ginaSeverityTitle;

  /// GINA treatment step
  ///
  /// In en, this message translates to:
  /// **'GINA Step'**
  String get ginaStep;

  /// Button text to save medical record
  ///
  /// In en, this message translates to:
  /// **'Save Data'**
  String get saveData;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'URGENT'**
  String get urgent;

  /// No description provided for @generateMedicalReport.
  ///
  /// In en, this message translates to:
  /// **'Generate Medical Report'**
  String get generateMedicalReport;

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// No description provided for @generatingReport.
  ///
  /// In en, this message translates to:
  /// **'Generating report...'**
  String get generatingReport;

  /// No description provided for @downloadingReport.
  ///
  /// In en, this message translates to:
  /// **'Downloading report...'**
  String get downloadingReport;

  /// No description provided for @reportGeneratedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Report generated successfully!'**
  String get reportGeneratedSuccessfully;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share Report'**
  String get shareReport;

  /// No description provided for @failedToGenerateReport.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate report.'**
  String get failedToGenerateReport;

  /// No description provided for @reportPeriod.
  ///
  /// In en, this message translates to:
  /// **'Report Period'**
  String get reportPeriod;

  /// No description provided for @includePredictions.
  ///
  /// In en, this message translates to:
  /// **'Include AI Predictions'**
  String get includePredictions;

  /// No description provided for @generateReport.
  ///
  /// In en, this message translates to:
  /// **'Generate Report'**
  String get generateReport;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get question;

  /// Section title for prediction detail cards
  ///
  /// In en, this message translates to:
  /// **'Prediction Details'**
  String get detailsPredictions;

  /// Section title for the next scheduled treatment
  ///
  /// In en, this message translates to:
  /// **'Next Treatment'**
  String get prochainTraitement;

  /// Placeholder when no treatment is found
  ///
  /// In en, this message translates to:
  /// **'No treatment scheduled'**
  String get aucunTraitement;

  /// Label for export/share report action
  ///
  /// In en, this message translates to:
  /// **'Export Medical Report'**
  String get exportMedicalReport;

  /// Title for the instant symptom tracker FAB sheet
  ///
  /// In en, this message translates to:
  /// **'Symptom Tracker'**
  String get symptomTracker;

  /// Label for trigger history view
  ///
  /// In en, this message translates to:
  /// **'Trigger Log'**
  String get triggerLog;

  /// Generic share action label
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get partager;

  /// No description provided for @riskLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get riskLow;

  /// No description provided for @riskMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get riskMedium;

  /// No description provided for @riskHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get riskHigh;

  /// No description provided for @riskCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get riskCritical;

  /// No description provided for @factorPollution.
  ///
  /// In en, this message translates to:
  /// **'Pollution'**
  String get factorPollution;

  /// No description provided for @factorPollen.
  ///
  /// In en, this message translates to:
  /// **'Pollen'**
  String get factorPollen;

  /// No description provided for @factorHighHR.
  ///
  /// In en, this message translates to:
  /// **'High HR'**
  String get factorHighHR;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'remaining'**
  String get remaining;

  /// No description provided for @dosagePuffs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 puffs} =1{1 puff} other{{count} puffs}}'**
  String dosagePuffs(int count);

  /// No description provided for @timeRemainingHoursMins.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {mins}min'**
  String timeRemainingHoursMins(int hours, int mins);

  /// No description provided for @timeRemainingMinsSecs.
  ///
  /// In en, this message translates to:
  /// **'{mins}min {secs}s'**
  String timeRemainingMinsSecs(int mins, int secs);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
