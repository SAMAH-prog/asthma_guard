import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/models/emergency_contact.dart';
import 'package:asthmaguard2/repositories/emergency_contact_repository.dart';
import 'package:asthmaguard2/services/emergency_sms_service.dart';

class EmergencyProvider with ChangeNotifier {
  final EmergencyContactRepository _repository = EmergencyContactRepository();
  final EmergencySmsService _smsService = EmergencySmsService();

  EmergencyContact? _contact;
  bool _isLoading = false;
  String? _error;

  EmergencyContact? get contact => _contact;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadContact() async {
    _isLoading = true;
    notifyListeners();
    try {
      _contact = await _repository.getContact();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveContact(EmergencyContact contact) async {
    if (!contact.isValid) {
      _error = 'Invalid contact information';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.saveContact(contact);
      _contact = contact;
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteContact() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteContact();
      _contact = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Trigger emergency alert if critical risk
  Future<bool> triggerEmergencyAlert(double riskScore, String riskLevel, {String? details}) async {
    if (_contact == null || riskScore < 80 || !['high', 'critical', 'danger', 'extreme'].contains(riskLevel.toLowerCase())) {
      return false;
    }
    return await _smsService.sendEmergencyAlert(
      contact: _contact!,
      riskScore: riskScore,
      riskLevel: riskLevel,
      additionalInfo: details,
    );
  }
}