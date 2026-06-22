import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:asthmaguard2/models/emergency_contact.dart';

class EmergencySmsService {
  static final EmergencySmsService _instance = EmergencySmsService._internal();
  factory EmergencySmsService() => _instance;
  EmergencySmsService._internal();

  /// Open SMS app with pre-filled message (most reliable method)
  Future<bool> sendEmergencyAlert({
    required EmergencyContact contact,
    required double riskScore,
    required String riskLevel,
    String? additionalInfo,
  }) async {
    if (!contact.isValid) {
      debugPrint('Invalid emergency contact');
      return false;
    }

    final message = _buildAlertMessage(riskScore, riskLevel, additionalInfo);
    
    // Create SMS URI
    final Uri smsUri = Uri.parse(
      'sms:${contact.phoneNumber}?body=${Uri.encodeComponent(message)}',
    );

    try {
      final launched = await launchUrl(
        smsUri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        debugPrint('SMS app opened successfully for ${contact.phoneNumber}');
        return true;
      } else {
        debugPrint('Could not open SMS app');
        return false;
      }
    } catch (e) {
      debugPrint('Error launching SMS: $e');
      return false;
    }
  }

  String _buildAlertMessage(double riskScore, String riskLevel, String? additionalInfo) {
    final timestamp = DateTime.now().toString().substring(0, 16);
    String msg = "🚨 AsthmaGuard Alert: Critical asthma risk detected (${riskScore.toStringAsFixed(0)}%) - $riskLevel.\n"
        "Please contact the user immediately!\n"
        "Time: $timestamp";

    if (additionalInfo != null && additionalInfo.isNotEmpty) {
      msg += "\n\nDetails: $additionalInfo";
    }
    return msg;
  }
}