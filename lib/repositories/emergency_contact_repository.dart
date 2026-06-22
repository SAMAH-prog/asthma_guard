import 'package:shared_preferences/shared_preferences.dart';
import 'package:asthmaguard2/models/emergency_contact.dart';
import 'dart:convert';

class EmergencyContactRepository {
  static const String _key = 'emergency_contact';

  Future<EmergencyContact?> getContact() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return null;
    try {
      return EmergencyContact.fromJson(json.decode(jsonStr));
    } catch (e) {
      return null;
    }
  }

  Future<void> saveContact(EmergencyContact contact) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(contact.toJson()));
  }

  Future<void> deleteContact() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}