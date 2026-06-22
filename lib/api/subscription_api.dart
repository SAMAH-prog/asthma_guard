import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/api_client.dart';
import 'package:asthmaguard2/models/subscription_model.dart';

/// Handles all subscription-related API calls for AsthmaGuard.
class SubscriptionApi {
  final ApiClient _apiClient;

  /// Endpoint that returns the subscription status for a given user.
  static const String _subscriptionStatusEndpoint = '/api/subscription/status';

  SubscriptionApi(this._apiClient);

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Fetches the subscription status for [userId].
  ///
  /// Returns a [Subscription] when the backend responds with subscription data,
  /// or `null` when the user has no subscription on record (HTTP 404) or when
  /// the response payload contains no subscription data.
  ///
  /// Throws an [ApiException] for any other non-2xx response or network error.
  Future<Subscription?> getSubscriptionStatus(String userId) async {
    if (kDebugMode) {
      print('SUBSCRIPTION API: fetching status for userId=$userId');
    }

    try {
      final response = await _apiClient.get(
        '$_subscriptionStatusEndpoint?user_id=$userId',
        requiresAuth: true,
      );

      if (kDebugMode) {
        print('SUBSCRIPTION API RESPONSE: $response');
      }

      // No subscription data in the response body.
      if (response == null) return null;

      // Accept both shapes: the subscription object at root level, or nested
      // under a 'subscription' key (e.g. { "subscription": { ... } }).
      final Map<String, dynamic>? subscriptionJson = _extractSubscriptionMap(
        response,
      );

      if (subscriptionJson == null) {
        if (kDebugMode) {
          print(
            'SUBSCRIPTION API: response contained no subscription data — '
            'returning null.',
          );
        }
        return null;
      }

      return Subscription.fromJson(subscriptionJson);
    } on ApiException catch (e) {
      // A 404 means this user simply has no subscription yet; treat as null.
      if (e.statusCode == 404) {
        if (kDebugMode) {
          print(
            'SUBSCRIPTION API: 404 received — user $userId has no '
            'subscription.',
          );
        }
        return null;
      }

      if (kDebugMode) {
        print('SUBSCRIPTION API ERROR: $e');
      }
      // Re-throw any other API error so callers / providers can handle it.
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        print('SUBSCRIPTION API UNEXPECTED ERROR: $e');
      }
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  /// Extracts a `Map<String, dynamic>` that represents the subscription object
  /// from [response], regardless of whether it sits at the root or under a
  /// `"subscription"` key.
  ///
  /// Returns `null` when no suitable map can be found.
  Map<String, dynamic>? _extractSubscriptionMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      // Prefer the dedicated 'subscription' key when present.
      if (response.containsKey('subscription') &&
          response['subscription'] is Map<String, dynamic>) {
        return response['subscription'] as Map<String, dynamic>;
      }

      // Fall back to treating the root object as the subscription itself,
      // provided it contains the expected discriminator keys.
      if (response.containsKey('id_abonnement') ||
          response.containsKey('idAbonnement')) {
        return response;
      }
    }

    return null;
  }
}