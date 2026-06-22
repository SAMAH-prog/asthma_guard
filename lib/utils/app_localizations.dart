import 'package:asthmaguard2/utils/localization_helper.dart';

// Classe utilitaire pour accéder aux traductions depuis n'importe où dans l'application
class AppLocalizations {
  static LocalizationHelper get _localization => LocalizationHelper.instance;

  // Méthode pour obtenir une traduction par sa clé
  static String translate(String key) {
    return _localization.translate(key);
  }

  // Méthode pour obtenir les traductions spécifiques
  static String get settings => _localization.settings;
  static String get theme => _localization.theme;
  static String get language => _localization.language;
  static String get darkMode => _localization.darkMode;
  static String get lightMode => _localization.lightMode;
  static String get about => _localization.about;
  static String get version => _localization.version;

  // Traductions pour les informations sur l'asthme
  static String get asthmaInfo => _localization.asthmaInfo;
  static String get whatIsAsthma => _localization.whatIsAsthma;
  static String get asthmaTriggers => _localization.asthmaTriggers;
  static String get managingAsthma => _localization.managingAsthma;

  // Traductions pour les écrans principaux
  static String get home => translate('home');
  static String get profile => translate('profile');
  static String get airQuality => translate('airQuality');
  static String get medications => translate('medications');
  static String get symptoms => translate('symptoms');
  static String get triggers => translate('triggers');
  static String get dashboard => translate('dashboard');

  // Traductions pour les boutons et actions communes
  static String get save => translate('save');
  static String get cancel => translate('cancel');
  static String get delete => translate('delete');
  static String get edit => translate('edit');
  static String get add => translate('add');
  static String get search => translate('search');
  static String get refresh => translate('refresh');

  // Traductions pour l'authentification
  static String get login => translate('login');
  static String get register => translate('register');
  static String get email => translate('email');
  static String get password => translate('password');
  static String get forgotPassword => translate('forgotPassword');
  static String get logout => translate('logout');
}
