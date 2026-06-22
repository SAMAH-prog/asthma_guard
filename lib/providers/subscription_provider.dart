import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/subscription_api.dart';
import 'package:asthmaguard2/models/subscription_model.dart';

/// Lifecycle states for the subscription fetch operation.
enum SubscriptionStatus {
  /// No fetch has been attempted yet.
  initial,

  /// A network request is in flight.
  loading,

  /// Data was fetched successfully (may be null — no subscription on record).
  loaded,

  /// The last fetch ended with an error.
  error,
}

/// Manages the current user's subscription state globally.
///
/// Usage in widgets:
/// ```dart
/// // Read-only (no rebuild on change):
/// context.read<SubscriptionProvider>().isPremium
///
/// // Reactive (rebuilds on change):
/// context.watch<SubscriptionProvider>().isPremium
/// ```
///
/// Theme / language changes never reset this provider because it sits above
/// [SettingsProvider] in the widget tree and holds no locale or theme state
/// of its own.
class SubscriptionProvider with ChangeNotifier {
  final SubscriptionApi _subscriptionApi;

  SubscriptionStatus _status = SubscriptionStatus.initial;
  Subscription? _subscription;
  String? _errorMessage;

  /// Tracks the userId for which data was last fetched so we can detect
  /// user-switches (e.g. after logout → login with a different account).
  String? _lastFetchedUserId;

  SubscriptionProvider(this._subscriptionApi);

  // ---------------------------------------------------------------------------
  // Public getters
  // ---------------------------------------------------------------------------

  SubscriptionStatus get status => _status;
  Subscription? get subscription => _subscription;
  String? get errorMessage => _errorMessage;

  /// `true` when the user has an active or trial subscription.
  ///
  /// This is the primary gate used throughout the app to decide whether
  /// prediction features are accessible.
  bool get isPremium =>
      _subscription != null && _subscription!.isAccessGranted;

  //bool get isPremium => true; // 🔴 FORCE TO TRUE FOR TESTING PREDICTIONS

  /// Convenience alias — `true` while a network request is in progress.
  bool get isLoading => _status == SubscriptionStatus.loading;

  /// `true` when data has been fetched but no subscription was found for this
  /// user (they are on the free tier).
  bool get isFree =>
     _status == SubscriptionStatus.loaded && _subscription == null;
  
  //bool get isFree => false; // 🔴 FORCE TO FALSE SO FREE UI DOESN'T CONFUSE THE APP
  // ---------------------------------------------------------------------------
  // State management
  // ---------------------------------------------------------------------------

  /// Fetches subscription status for [userId] from the backend.
  ///
  /// Safe to call multiple times — it skips the network if the data for this
  /// [userId] is already loaded, unless [forceRefresh] is `true`.
  ///
  /// Call this once after a successful login:
  /// ```dart
  /// await context.read<SubscriptionProvider>().fetchSubscription(userId);
  /// ```
  Future<void> fetchSubscription(
    String userId, {
    bool forceRefresh = false,
  }) async {
    // Skip if we already have fresh data for this user.
    if (!forceRefresh &&
        _status == SubscriptionStatus.loaded &&
        _lastFetchedUserId == userId) {
      if (kDebugMode) {
        print(
          'SUBSCRIPTION PROVIDER: data already loaded for userId=$userId, '
          'skipping fetch.',
        );
      }
      return;
    }

    _setLoading();

    try {
      if (kDebugMode) {
        print('SUBSCRIPTION PROVIDER: fetching for userId=$userId');
      }

      final subscription =
          await _subscriptionApi.getSubscriptionStatus(userId);

      _subscription = subscription;
      _lastFetchedUserId = userId;
      _status = SubscriptionStatus.loaded;
      _errorMessage = null;

      if (kDebugMode) {
        print(
          'SUBSCRIPTION PROVIDER: loaded — subscription=$subscription, '
          'isPremium=$isPremium',
        );
      }
    } catch (e) {
      _status = SubscriptionStatus.error;
      _errorMessage = e.toString();

      if (kDebugMode) {
        print('SUBSCRIPTION PROVIDER ERROR: $e');
      }
    } finally {
      notifyListeners();
    }
  }

  /// Clears all subscription state.
  ///
  /// Call this when the user logs out so the next login starts fresh:
  /// ```dart
  /// context.read<SubscriptionProvider>().clear();
  /// ```
  void clear() {
    if (kDebugMode) {
      print('SUBSCRIPTION PROVIDER: clearing state (user logged out).');
    }
    _subscription = null;
    _lastFetchedUserId = null;
    _status = SubscriptionStatus.initial;
    _errorMessage = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _setLoading() {
    _status = SubscriptionStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }
}