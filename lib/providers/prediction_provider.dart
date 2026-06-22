import 'package:flutter/material.dart';
import 'package:intl/intl.dart';                    // ← Added for DateFormat


enum RiskLevel { faible, moyen, eleve, critique }

extension RiskLevelExtension on RiskLevel {
  Color get color {
    switch (this) {
      case RiskLevel.faible:   return Colors.green;
      case RiskLevel.moyen:    return Colors.orange;
      case RiskLevel.eleve:    return Colors.deepOrange;
      case RiskLevel.critique: return Colors.red;
    }
  }

  String get label {
    switch (this) {
      case RiskLevel.faible:   return "Faible";
      case RiskLevel.moyen:    return "Moyen";
      case RiskLevel.eleve:    return "Élevé";
      case RiskLevel.critique: return "CRITIQUE";
    }
  }
}

class CombinedPrediction {
  final double longTermRisk;        // XGBoost → 0-100
  final double imminentProbability; // Causal-TFT → 0-1
  final RiskLevel environmentalRisk; // Fuzzy Logic
  final String topFactors;
  final DateTime timestamp;

  CombinedPrediction({
    required this.longTermRisk,
    required this.imminentProbability,
    required this.environmentalRisk,
    required this.topFactors,
    required this.timestamp,
  });

  RiskLevel get overallRisk {
    if (imminentProbability > 0.7 || longTermRisk > 80) return RiskLevel.critique;
    if (imminentProbability > 0.4 || longTermRisk > 60) return RiskLevel.eleve;
    if (imminentProbability > 0.2 || longTermRisk > 40) return RiskLevel.moyen;
    return RiskLevel.faible;
  }
}

class PredictionProvider with ChangeNotifier {
  CombinedPrediction? _currentPrediction;
  List<Map<String, dynamic>> _predictionHistory = [];
  bool _isLoading = false;
  String? _error;

  CombinedPrediction? get currentPrediction => _currentPrediction;
  List<Map<String, dynamic>> get predictionHistory => _predictionHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Mock data for now (you already have Python models)
  Future<void> fetchPredictions(BuildContext context) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 1200));

      // Mock realistic data (you can change values to test different scenarios)
      _currentPrediction = CombinedPrediction(
        longTermRisk: 67.0,           // XGBoost output
        imminentProbability: 0.38,    // Causal-TFT output
        environmentalRisk: RiskLevel.moyen,
        topFactors: "Pollution PM2.5 + FC Élevée + Pollen",
        timestamp: DateTime.now(),
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Future method when you connect real backend
  // Future<void> fetchRealPredictions() async { ... }


  
}