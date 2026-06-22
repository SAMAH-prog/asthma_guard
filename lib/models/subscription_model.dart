import 'package:flutter/foundation.dart';

/// Represents the subscription status of a user in AsthmaGuard.
///
/// [typeAbonnement] is either `'monthly'` or `'yearly'`.
/// [status] is one of `'active'`, `'trial'`, or `'expired'`.
class Subscription {
  final String idAbonnement;
  final String typeAbonnement;
  final String status;
  final DateTime dateFin;
  final bool enPeriodeDEssai;

  const Subscription({
    required this.idAbonnement,
    required this.typeAbonnement,
    required this.status,
    required this.dateFin,
    required this.enPeriodeDEssai,
  });

  // ---------------------------------------------------------------------------
  // Derived helpers
  // ---------------------------------------------------------------------------

  /// Returns `true` when the subscription grants access to predictions.
  bool get isAccessGranted => status == 'active' || status == 'trial';

  /// Returns `true` when the subscription has lapsed.
  bool get isExpired => status == 'expired';

  // ---------------------------------------------------------------------------
  // Serialisation
  // ---------------------------------------------------------------------------

  factory Subscription.fromJson(Map<String, dynamic> json) {
    debugPrint('SUBSCRIPTION JSON: $json');

    // Accept both ISO-8601 strings and epoch-millisecond integers for dateFin.
    final rawDateFin = json['date_fin'] ?? json['dateFin'];
    DateTime parsedDateFin;
    if (rawDateFin is int) {
      parsedDateFin = DateTime.fromMillisecondsSinceEpoch(rawDateFin);
    } else if (rawDateFin is String) {
      parsedDateFin = DateTime.parse(rawDateFin);
    } else {
      throw FormatException(
        'Subscription.fromJson: unexpected type for date_fin / dateFin: '
        '${rawDateFin.runtimeType}',
      );
    }

    return Subscription(
      idAbonnement: json['id_abonnement']?.toString() ??
          json['idAbonnement']?.toString() ??
          (throw FormatException(
              'Subscription.fromJson: missing id_abonnement / idAbonnement')),
      typeAbonnement: json['type_abonnement'] ?? json['typeAbonnement'] ?? '',
      status: json['status'] ?? '',
      dateFin: parsedDateFin,
      enPeriodeDEssai:
          json['en_periode_d_essai'] ?? json['enPeriodeDEssai'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_abonnement': idAbonnement,
      'type_abonnement': typeAbonnement,
      'status': status,
      'date_fin': dateFin.toIso8601String(),
      'en_periode_d_essai': enPeriodeDEssai,
    };
  }

  // ---------------------------------------------------------------------------
  // Utilities
  // ---------------------------------------------------------------------------

  Subscription copyWith({
    String? idAbonnement,
    String? typeAbonnement,
    String? status,
    DateTime? dateFin,
    bool? enPeriodeDEssai,
  }) {
    return Subscription(
      idAbonnement: idAbonnement ?? this.idAbonnement,
      typeAbonnement: typeAbonnement ?? this.typeAbonnement,
      status: status ?? this.status,
      dateFin: dateFin ?? this.dateFin,
      enPeriodeDEssai: enPeriodeDEssai ?? this.enPeriodeDEssai,
    );
  }

  @override
  String toString() {
    return 'Subscription('
        'idAbonnement: $idAbonnement, '
        'typeAbonnement: $typeAbonnement, '
        'status: $status, '
        'dateFin: $dateFin, '
        'enPeriodeDEssai: $enPeriodeDEssai'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Subscription &&
        other.idAbonnement == idAbonnement &&
        other.typeAbonnement == typeAbonnement &&
        other.status == status &&
        other.dateFin == dateFin &&
        other.enPeriodeDEssai == enPeriodeDEssai;
  }

  @override
  int get hashCode => Object.hash(
        idAbonnement,
        typeAbonnement,
        status,
        dateFin,
        enPeriodeDEssai,
      );
}