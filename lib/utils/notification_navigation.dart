import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:asthmaguard2/services/prediction_notification_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// NotificationNavigation
//
// Singleton that:
//   1. Owns the GlobalKey<NavigatorState> used as `navigatorKey` in
//      MaterialApp — enabling navigation from anywhere (incl. background
//      notification callbacks).
//   2. Exposes [handleNotificationResponse] which is registered as the
//      `onDidReceiveNotificationResponse` handler in BOTH
//      TraitementNotificationService and PredictionNotificationService.
//   3. Routes prediction alerts to the correct PredictionScreen tab based
//      on the notification payload prefix.
//
// PredictionScreen tab indices:
//   0 → LongTerm      (not used by notifications)
//   1 → ShortTerm     ← Crisis alerts
//   2 → Environmental ← Environmental alerts
// ─────────────────────────────────────────────────────────────────────────────

class NotificationNavigation {
  NotificationNavigation._();

  static final NotificationNavigation _instance = NotificationNavigation._();
  static NotificationNavigation get instance => _instance;

  /// Registered as `navigatorKey` on the root [MaterialApp].
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Tab index constants for PredictionScreen
  static const int _shortTermTabIndex = 1;
  static const int _environmentalTabIndex = 2;

  // ── Public entry-point ────────────────────────────────────────────────────

  /// Must be registered as `onDidReceiveNotificationResponse` in both
  /// [TraitementNotificationService] and [PredictionNotificationService].
  ///
  /// ```dart
  /// await _notifications.initialize(
  ///   initSettings,
  ///   onDidReceiveNotificationResponse:
  ///       NotificationNavigation.instance.handleNotificationResponse,
  /// );
  /// ```
  void handleNotificationResponse(NotificationResponse details) {
    final payload = details.payload ?? '';
    debugPrint('[NotificationNavigation] payload received: $payload');
    _handlePayload(payload);
  }

  // ── Payload routing ───────────────────────────────────────────────────────

  void _handlePayload(String payload) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      debugPrint('[NotificationNavigation] navigator not ready, skipping.');
      return;
    }

    if (payload.startsWith(PredictionPayload.crisisPrefix)) {
      // Crisis alert → PredictionScreen opened at ShortTerm tab (index 1)
      _navigateToPrediction(navigator, initialTabIndex: _shortTermTabIndex);
    } else if (payload.startsWith(PredictionPayload.environmentalPrefix)) {
      // Environmental alert → PredictionScreen at Environmental tab (index 2)
      _navigateToPrediction(navigator,
          initialTabIndex: _environmentalTabIndex);
    } else if (payload.isNotEmpty) {
      // Legacy traitement payload — navigate to treatment list
      _navigateToTreatmentList(navigator);
    }
    // Empty payload: do nothing
  }

  // ── Navigation helpers ────────────────────────────────────────────────────

  void _navigateToPrediction(
    NavigatorState navigator, {
    required int initialTabIndex,
  }) {
    navigator.pushNamed(
      '/prediction',
      arguments: PredictionNavArgs(initialTabIndex: initialTabIndex),
    );
  }

  void _navigateToTreatmentList(NavigatorState navigator) {
    navigator.pushNamed('/treatments');
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PredictionNavArgs
//
// Passed as `arguments` to the '/prediction' named route so PredictionScreen
// can open on the correct tab.
//
// Usage in PredictionScreen:
//
//   @override
//   Widget build(BuildContext context) {
//     final args = ModalRoute.of(context)?.settings.arguments;
//     final initialTab =
//         (args is PredictionNavArgs) ? args.initialTabIndex : 0;
//
//     return DefaultTabController(
//       length: 3,
//       initialIndex: initialTab,   // ← add this
//       child: Scaffold(...)
//     );
//   }
// ─────────────────────────────────────────────────────────────────────────────

class PredictionNavArgs {
  final int initialTabIndex;
  const PredictionNavArgs({required this.initialTabIndex});
}