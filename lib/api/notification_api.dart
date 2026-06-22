import 'package:flutter/foundation.dart';
import 'package:asthmaguard2/api/api_client.dart';
//import 'package:asthma_guard/models/notification_model.dart'; // Créez votre modèle ici

class NotificationApi {
  final ApiClient _apiClient;

  NotificationApi(this._apiClient);

  /// 8.1 GET /api/notifications
  Future<List<dynamic>> getNotifications() async {
    try {
      final response = await _apiClient.get('/api/notifications', requiresAuth: true);
      if (response is List) {
        return response;
      } else if (response is Map && response.containsKey('data')) {
        return response['data'] as List;
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('Error fetching notifications: $e');
      rethrow;
    }
  }

  /// 8.2 PUT /api/notifications/{id}/read
  Future<void> markAsRead(int id) async {
    try {
      await _apiClient.put('/api/notifications/$id/read', body: {}, requiresAuth: true);
    } catch (e) {
      if (kDebugMode) print('Error marking notification as read: $e');
      rethrow;
    }
  }
}