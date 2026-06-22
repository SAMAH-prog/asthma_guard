import 'package:asthmaguard2/models/air_quality.dart';
import 'package:asthmaguard2/models/openaq_air_quality.dart';
import 'package:asthmaguard2/models/parameter.dart';

/// Classe utilitaire pour convertir les données OpenAQ au format utilisé par l'application
class OpenAQAdapter {
  /// Convertit un objet OpenAQAirQuality en AirQuality
  static AirQuality convertToAirQuality(OpenAQAirQuality openAQData) {
    // Créer un objet Parameter à partir des paramètres OpenAQ
    final Parameter parameters = _createParametersFromOpenAQ(openAQData);
    
    // Créer un objet AirQuality
    return AirQuality(
      date: openAQData.dateTime,
      latitude: openAQData.location.latitude,
      longitude: openAQData.location.longitude,
      locationName: openAQData.location.name,
      source: openAQData.source,
      parameters: parameters,
      // Nous n'avons pas de score de risque dans les données OpenAQ,
      // il faudrait le calculer séparément
      riskScore: null,
      predictionNotes: 'Data from OpenAQ',
    );
  }
  
  /// Crée un objet Parameter à partir des paramètres OpenAQ
  static Parameter _createParametersFromOpenAQ(OpenAQAirQuality openAQData) {
    // Extraire les valeurs des paramètres
    final Map<String, OpenAQParameter> parameters = openAQData.parameters;
    
    // Créer un objet Parameter
    return Parameter(
      pm25: parameters.containsKey('pm25') ? parameters['pm25']!.value : null,
      pm10: parameters.containsKey('pm10') ? parameters['pm10']!.value : null,
      o3: parameters.containsKey('o3') ? parameters['o3']!.value : null,
      no2: parameters.containsKey('no2') ? parameters['no2']!.value : null,
      so2: parameters.containsKey('so2') ? parameters['so2']!.value : null,
      co: parameters.containsKey('co') ? parameters['co']!.value : null,
      // OpenAQ ne fournit pas ces paramètres, donc ils sont null
      bc: null,
      nh3: null,
      temperature: null,
      humidity: null,
    );
  }
  
  /// Convertit un objet AirQuality en format JSON pour l'API de calcul de risque
  static Map<String, dynamic> convertToRiskScoreFormat(AirQuality airQuality) {
    final Map<String, dynamic> data = {
      'latitude': airQuality.latitude,
      'longitude': airQuality.longitude,
      'location_name': airQuality.locationName ?? 'OpenAQ Location',
      'source': airQuality.source,
      'prediction_notes': airQuality.predictionNotes ?? 'Generated from OpenAQ data',
    };
    
    // Ajouter les paramètres s'ils existent
    if (airQuality.parameters != null) {
      data['parameters'] = airQuality.parameters!.toCreateJson();
    }
    
    return data;
  }
}
