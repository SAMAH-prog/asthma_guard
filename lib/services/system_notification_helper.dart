import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A helper class to show system notifications using platform channels.
/// This avoids using external packages that might cause compilation issues.
class SystemNotificationHelper {
  static const platform = MethodChannel('com.asthma_guard/notifications');

  /// Show a system notification
  static Future<bool> showNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    try {
      debugPrint('SystemNotificationHelper: Attempting to show notification: $title - $body');

      final result = await platform.invokeMethod('showNotification', {
        'id': id,
        'title': title,
        'body': body,
      });

      debugPrint('SystemNotificationHelper: Notification result: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('SystemNotificationHelper: Error showing notification: ${e.message}');
      debugPrint('SystemNotificationHelper: Error details: ${e.details}');
      return false;
    } catch (e) {
      debugPrint('SystemNotificationHelper: Unexpected error: $e');
      return false;
    }
  }
}
