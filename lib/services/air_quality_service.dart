import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/air_quality_api.dart';
import 'package:asthmaguard2/models/air_quality.dart';
import 'package:asthmaguard2/providers/auth_provider.dart';
import 'package:asthmaguard2/services/openaq_service.dart';

/// Service for handling air quality data
class AirQualityService {
  final AirQualityApi _airQualityApi;
  final OpenAQService _openAQService;
  
  AirQualityService(this._airQualityApi) : _openAQService = OpenAQService();
  
  /// Get air quality data for the user's location
  Future<AirQuality> getAirQualityForUserLocation(AuthProvider authProvider) async {
    try {
      // Get user location from storage
      final locationData = await _openAQService.getUserLocation(authProvider);
      
      if (kDebugMode) {
        print('Getting air quality for location: ${locationData['latitude']}, ${locationData['longitude']}');
      }
      
      // Fetch air quality data from OpenAQ
      final openAQData = await _openAQService.fetchAirQuality(
        latitude: locationData['latitude'],
        longitude: locationData['longitude'],
      );
      
      // Convert to AirQuality model
      final airQuality = _openAQService.convertToAirQuality(openAQData, locationData);
      
      return airQuality;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting air quality for user location: $e');
      }
      rethrow;
    }
  }
  
  /// Calculate risk score for air quality data
  Future<Map<String, dynamic>> calculateRiskScore(AirQuality airQuality) async {
    try {
      // Format air quality data for risk API
      final formattedData = _openAQService.formatForRiskApi(airQuality);
      
      // Send to risk score API
      final riskScoreData = await _airQualityApi.calculateRiskScore(
        date: airQuality.date,
        airQualityData: formattedData,
      );
      
      return riskScoreData;
    } catch (e) {
      if (kDebugMode) {
        print('Error calculating risk score: $e');
      }
      rethrow;
    }
  }
  
  /// Update air quality with risk score
  AirQuality updateAirQualityWithRiskScore(
    AirQuality airQuality, 
    Map<String, dynamic> riskScoreData
  ) {
    if (riskScoreData.containsKey('risk_score')) {
      final riskScore = riskScoreData['risk_score'] is String
          ? double.parse(riskScoreData['risk_score'])
          : riskScoreData['risk_score']?.toDouble();
          
      return airQuality.copyWith(
        riskScore: riskScore,
        predictionNotes: riskScoreData['prediction_notes'] ?? airQuality.predictionNotes,
      );
    }
    
    return airQuality;
  }
}
