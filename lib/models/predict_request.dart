class PredictRequest {
  final int? userId;
  final int age;
  final String asthmaSeverity;
  final String knownTriggers;
  final double pm25;
  final double pm10;
  final double o3;
  final double no2;
  final double so2;
  final double co;
  final double bc;
  final double nh3;
  final double temperature;
  final double humidity;

  PredictRequest({
    this.userId,
    required this.age,
    required this.asthmaSeverity,
    required this.knownTriggers,
    required this.pm25,
    required this.pm10,
    required this.o3,
    required this.no2,
    required this.so2,
    required this.co,
    required this.bc,
    required this.nh3,
    required this.temperature,
    required this.humidity,
  });

  Map<String, dynamic> toJson() {
    return {
      if (userId != null) 'user_id': userId,
      'age': age,
      'asthma_severity': asthmaSeverity,
      'known_triggers': knownTriggers,
      'pm25': pm25,
      'pm10': pm10,
      'o3': o3,
      'no2': no2,
      'so2': so2,
      'co': co,
      'bc': bc,
      'nh3': nh3,
      'temperature': temperature,
      'humidity': humidity,
    };
  }
}

class PredictResponse {
  final double probability;
  final String riskLevel;
  final String symptomType;

  PredictResponse({
    required this.probability,
    required this.riskLevel,
    required this.symptomType,
  });

  factory PredictResponse.fromJson(Map<String, dynamic> json) {
    // Extraire la probabilité
    double probability = 0.0;
    if (json.containsKey('probability_percentage')) {
      if (json['probability_percentage'] is int) {
        probability = (json['probability_percentage'] as int).toDouble();
      } else if (json['probability_percentage'] is double) {
        probability = json['probability_percentage'];
      } else if (json['probability_percentage'] is String) {
        probability = double.tryParse(json['probability_percentage']) ?? 0.0;
      }
    }

    // Extraire le niveau de risque
    String riskLevel = json['risk_level'] ?? 'Medium';

    // Extraire le type de symptôme
    String symptomType = json['predicted_symptom'] ?? 'Wheezing';

    return PredictResponse(
      probability: probability,
      riskLevel: riskLevel,
      symptomType: symptomType,
    );
  }
}
