import 'package:flutter/foundation.dart';

class Traitement {
  final String? id;
  final String? userId;
  final String nom; // Populated via selection from your predefined list
  final String dosage; // e.g., "2 bouffées", "10mg"
  final String posologie; // e.g., "08:00" (Time of intake)
  final String frequence; // e.g. "1 fois/jour", "2 fois/jour"
  final DateTime dateDebut; // Start date
  final int duree; // Duration in days
  final int? stockRestant;
  final bool isActif; // Controls whether notification reminders are active
  final bool
      hasActiveField; // Whether the backend explicitly provided an active field
  final String? notes;

  Traitement({
    this.id,
    this.userId,
    required this.nom,
    required this.dosage,
    required this.posologie,
    required this.frequence,
    required this.dateDebut,
    required this.duree,
    this.stockRestant,
    this.isActif = true,
    this.hasActiveField = false,
    this.notes,
  });

  factory Traitement.fromJson(Map<String, dynamic> json) {
    try {
      // Parse date_debut - REQUIRED, only fallback to now if truly missing
      DateTime dateDebut;
      if (json['date_debut'] != null &&
          json['date_debut'].toString().isNotEmpty) {
        dateDebut =
            DateTime.tryParse(json['date_debut'].toString()) ?? DateTime.now();
      } else if (json['start_date'] != null &&
          json['start_date'].toString().isNotEmpty) {
        dateDebut =
            DateTime.tryParse(json['start_date'].toString()) ?? DateTime.now();
      } else {
        dateDebut = DateTime.now();
      }
      // Parse duree - REQUIRED
      int dureeValue = 7;
      if (json['duree'] != null && json['duree'].toString().isNotEmpty) {
        dureeValue = json['duree'] is int
            ? json['duree'] as int
            : int.tryParse(json['duree'].toString()) ?? 7;
      }

      // Parse frequence - check all possible keys
      String frequenceValue = '1 fois/jour';
      if (json['frequence'] != null &&
          json['frequence'].toString().isNotEmpty) {
        frequenceValue = json['frequence'].toString();
      } else if (json['frequency_label'] != null &&
          json['frequency_label'].toString().isNotEmpty) {
        frequenceValue = json['frequency_label'].toString();
      }

      String? notesValue;
      if (json['notes'] != null && json['notes'].toString().isNotEmpty) {
        notesValue = json['notes'].toString();
      } else if (json['note'] != null && json['note'].toString().isNotEmpty) {
        notesValue = json['note'].toString();
      }

      // FIX: Parse isActif with explicit presence check.
      // Default to true only when the key is completely absent (new treatment).
      final bool isActifValue = _parseIsActif(json);
      final bool activeFieldPresent = containsActiveField(json);

      if (kDebugMode) {
        debugPrint(
            'Traitement.fromJson: id=${json['id']}, duree=$dureeValue, frequence=$frequenceValue, dateDebut=$dateDebut, notes=$notesValue, isActif=$isActifValue, hasActiveField=$activeFieldPresent');
      }

      return Traitement(
        id: json['id']?.toString(),
        userId: json['user_id']?.toString(),
        nom: json['nom']?.toString() ?? json['name']?.toString() ?? '',
        dosage: json['dosage']?.toString() ?? '',
        posologie: json['posologie']?.toString() ??
            json['frequency']?.toString() ??
            '',
        frequence: frequenceValue,
        dateDebut: dateDebut,
        duree: dureeValue,
        stockRestant: json['stock_restant'] is int
            ? json['stock_restant']
            : int.tryParse(json['stock_restant']?.toString() ?? ''),
        isActif: isActifValue,
        hasActiveField: activeFieldPresent,
        notes: notesValue,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Error parsing Traitement JSON: $e');
      // Fallback with required fields - extract what we can
      return Traitement(
        id: json['id']?.toString(),
        userId: json['user_id']?.toString(),
        nom: json['nom']?.toString() ?? 'Inconnu',
        dosage: json['dosage']?.toString() ?? '',
        posologie: json['posologie']?.toString() ?? '',
        frequence: json['frequence']?.toString() ?? '1 fois/jour',

        // On cherche 'date_debut' et on utilise tryParse
        dateDebut: (json['date_debut'] != null &&
                json['date_debut'].toString().isNotEmpty)
            ? DateTime.tryParse(json['date_debut'].toString()) ?? DateTime.now()
            : DateTime.now(),

        duree: (json['duree'] != null && json['duree'].toString().isNotEmpty)
            ? int.tryParse(json['duree'].toString()) ?? 7
            : 7,

        // FIX: Even in the fallback path, correctly parse isActif.
        isActif: _parseIsActif(json),
        hasActiveField: containsActiveField(json),
        notes: json['notes']?.toString() ?? '',
      );
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'nom': nom,
      'name': nom,
      'dosage': dosage,
      'frequency': posologie,
      'frequence': frequence,
      'date_debut': dateDebut.toIso8601String(),
      'duree': duree,
      'is_actif': isActif ? 1 : 0,
    };
    if (id != null) data['id'] = id;
    if (userId != null) data['user_id'] = userId;
    if (stockRestant != null) data['stock_restant'] = stockRestant;
    if (notes != null && notes!.isNotEmpty) data['notes'] = notes;
    data['is_active'] = isActif ? 1 : 0;
    return data;
  }

  // FIX: When the key is present and explicitly set to 0/false, honour it.
  // Only default to true when the key is COMPLETELY absent (brand-new record
  // that the backend didn't return an actif field for).
  static bool _parseIsActif(Map<String, dynamic> json) {
    // Check every field name the backend might use
    for (final key in ['is_actif', 'is_active', 'active', 'isActif']) {
      if (json.containsKey(key)) {
        final raw = json[key];
        if (raw == null) return false;
        if (raw is bool) return raw;
        if (raw is int) return raw == 1;
        if (raw is String) {
          final value = raw.toLowerCase();
          return value == 'true' ||
              value == '1' ||
              value == 'yes' ||
              value == 'active';
        }
        return false;
      }
    }
    // Key truly absent — default to true (reminders on for new treatments)
    return true;
  }

  static bool containsActiveField(Map<String, dynamic> json) {
    return json.containsKey('is_actif') ||
        json.containsKey('is_active') ||
        json.containsKey('active') ||
        json.containsKey('isActif');
  }

  Traitement copyWith({
    String? id,
    String? userId,
    String? nom,
    String? dosage,
    String? posologie,
    String? frequence,
    DateTime? dateDebut,
    int? duree,
    int? stockRestant,
    bool? isActif,
    bool? hasActiveField,
    String? notes,
  }) {
    return Traitement(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nom: nom ?? this.nom,
      dosage: dosage ?? this.dosage,
      posologie: posologie ?? this.posologie,
      frequence: frequence ?? this.frequence,
      dateDebut: dateDebut ?? this.dateDebut,
      duree: duree ?? this.duree,
      stockRestant: stockRestant ?? this.stockRestant,
      isActif: isActif ?? this.isActif,
      hasActiveField: hasActiveField ?? this.hasActiveField,
      notes: notes ?? this.notes,
    );
  }
}
