import 'package:flutter/foundation.dart';

class Medication {
  final int? id;
  final int? userId; // Rendu nullable car il peut être absent dans la réponse du serveur
  final String name;
  final String dosage;
  final String frequency;
  final String type;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Medication({
    this.id,
    this.userId, // Plus besoin d'être required
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.type,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    try {
      // Convertir l'ID en entier si présent
      int? id;
      if (json['id'] != null) {
        id = json['id'] is int ? json['id'] : int.tryParse(json['id'].toString());
      }

      // Convertir l'ID utilisateur en entier si présent
      int? userId;
      if (json['user_id'] != null) {
        userId = json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id'].toString());
      }

      // Vérifier si le champ is_active est présent
      bool isActive = true; // Par défaut, considérer le médicament comme actif
      if (json.containsKey('is_active')) {
        // Convertir en booléen selon le type
        if (json['is_active'] is bool) {
          isActive = json['is_active'];
        } else if (json['is_active'] is int) {
          isActive = json['is_active'] == 1;
        } else if (json['is_active'] is String) {
          isActive = json['is_active'].toLowerCase() == 'true' || json['is_active'] == '1';
        }
      }

      // Créer l'objet Medication
      return Medication(
        id: id,
        userId: userId,
        name: json['name'] ?? '',
        dosage: json['dosage'] ?? '',
        frequency: json['frequency'] ?? '',
        type: json['type'] ?? 'other',
        isActive: isActive,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'].toString())
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'].toString())
            : null,
      );
    } catch (e) {
      // En cas d'erreur, afficher les détails pour le débogage
      debugPrint('Error parsing Medication JSON: $e');
      debugPrint('JSON data: $json');

      // Retourner un objet Medication avec des valeurs par défaut
      return Medication(
        name: json['name'] ?? 'Unknown',
        dosage: json['dosage'] ?? '',
        frequency: json['frequency'] ?? '',
        type: json['type'] ?? 'other',
      );
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'type': type,
      'is_active': isActive ? 1 : 0,
    };

    // Ajouter les champs optionnels seulement s'ils ne sont pas null
    if (id != null) data['id'] = id;
    if (userId != null) data['user_id'] = userId;
    if (createdAt != null) data['created_at'] = createdAt!.toIso8601String();
    if (updatedAt != null) data['updated_at'] = updatedAt!.toIso8601String();

    return data;
  }

  Map<String, dynamic> toCreateJson() {
    // Format attendu par l'API pour la création d'un médicament
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'type': type,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'type': type,
    };
  }

  Medication copyWith({
    int? id,
    int? userId,
    String? name,
    String? dosage,
    String? frequency,
    String? type,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medication(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
