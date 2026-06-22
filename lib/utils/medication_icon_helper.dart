import 'package:flutter/material.dart';

/// Categorises a medication by name and returns a matching
/// [IconData] and a tint [Color] for the icon container.
///
/// Usage:
///   final info = MedicationIconHelper.forName(traitement.nom, theme);
///   // info.icon  → IconData
///   // info.color → Color used for both the container background (low opacity)
///   //              and the icon itself
class MedicationIconInfo {
  const MedicationIconInfo({required this.icon, required this.color});
  final IconData icon;
  final Color color;
}

enum _MedicationCategory { inhaler, tablet, unknown }

class MedicationIconHelper {
  MedicationIconHelper._();

  // ── Inhaler / bronchodilator / corticosteroid medications ──────────────────
  static const _inhalers = {
    'salbutamol',
    'ipratropium',
    'budesonide',
    'fluticasone',
    'formoterol',
    'salmeterol',
    'beclomethasone',
    'ciclesonide',
    'tiotropium',
    'vilanterol',
    'umeclidinium',
    'indacaterol',
    'aclidinium',
    'glycopyrronium',
  };

  // ── Tablet / oral medications ──────────────────────────────────────────────
  static const _tablets = {
    'montelukast',
    'prednisone',
    'prednisolone',
    'methylprednisolone',
    'dexamethasone',
    'zafirlukast',
    'theophylline',
    'aminophylline',
    'roflumilast',
    'zileuton',
  };

  static _MedicationCategory _categorise(String nom) {
    final key = nom.toLowerCase().trim();
    if (_inhalers.any((n) => key.contains(n))) return _MedicationCategory.inhaler;
    if (_tablets.any((n) => key.contains(n))) return _MedicationCategory.tablet;
    return _MedicationCategory.unknown;
  }

  /// Returns icon + colour info for the given medication [nom].
  /// [theme] is used to derive semantic colours so the widget
  /// automatically adapts to light/dark mode.
  static MedicationIconInfo forName(String nom, ThemeData theme) {
    switch (_categorise(nom)) {
      case _MedicationCategory.inhaler:
        // Teal/primary → visually represents airways / breathing
        return MedicationIconInfo(
          icon: Icons.air,
          color: theme.colorScheme.primary,
        );
      case _MedicationCategory.tablet:
        // Tertiary/orange-ish in the default scheme → pill / oral dose
        return MedicationIconInfo(
          icon: Icons.medication,
          color: theme.colorScheme.tertiary,
        );
      case _MedicationCategory.unknown:
        // Neutral fallback
        return MedicationIconInfo(
          icon: Icons.medical_services,
          color: theme.colorScheme.secondary,
        );
    }
  }

  /// Convenience: builds the rounded container with the correct icon inside.
  ///
  /// [size] is the Icon size. The container padding is fixed at 8 px on all
  /// sides to match the existing card style.
  static Widget buildIconContainer(
    String nom,
    ThemeData theme, {
    double size = 26,
  }) {
    final info = forName(nom, theme);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        // 12 % opacity tint keeps the background subtle yet identifiable
        color: info.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        info.icon,
        color: info.color,
        size: size,
      ),
    );
  }
}