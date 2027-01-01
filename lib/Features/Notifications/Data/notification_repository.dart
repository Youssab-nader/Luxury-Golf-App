import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';

/// Backend-agnostic contract for notifications & push device registration.
///
/// Ready to plug directly into Apidog's `user devices (for notifications)`
/// endpoints (e.g. FCM token registration) and real server notification feed.
abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications({
    required NotificationAudience audience,
  });

  Future<AppNotification> pushNotification(AppNotification notification);

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead(NotificationAudience audience);

  Future<void> deleteRead(NotificationAudience audience);

  /// Stub for FCM/device token registration with backend API.
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  });
}
