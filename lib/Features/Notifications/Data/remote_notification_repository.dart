import 'package:luxury_golf_app/Features/Notifications/Data/mock_notification_repository.dart';
import 'package:luxury_golf_app/Features/Notifications/Data/notification_repository.dart';
import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';
import 'package:luxury_golf_app/core/Config/app_keys_config.dart';
import 'package:luxury_golf_app/core/Data/Local_data/local_storage_service.dart';
import 'package:luxury_golf_app/core/Network/api_client.dart';
import 'package:luxury_golf_app/core/Network/api_endpoints.dart';

/// Backend-connected notification repository mapped to Apidog `/userDevices`.
///
/// NOTE: The backend OpenAPI 3.1.0 spec currently provides device-token
/// registration (`POST`/`PUT /userDevices`) for push notifications, with no
/// `GET /notifications` feed endpoint yet. In-app feed items are stored in
/// [MockNotificationRepository.instance] until the backend adds a feed API.
class RemoteNotificationRepository implements NotificationRepository {
  RemoteNotificationRepository({
    ApiClient? client,
    NotificationRepository? localFeedStore,
    String Function()? roleProvider,
  }) : _client = client ?? ApiClient(),
       _localFeedStore = localFeedStore ?? MockNotificationRepository.instance,
       _roleProvider = roleProvider ?? _defaultRole;

  final ApiClient _client;
  final NotificationRepository _localFeedStore;
  final String Function() _roleProvider;

  static String _defaultRole() {
    try {
      final role = PreferencesManager().getString(
        key: AppKeysConfig.userRoleKey,
      );
      return role == 'employee' ? 'Employees' : 'Users';
    } catch (_) {
      return 'Users';
    }
  }

  static String normalizePlatform(String platform) {
    final p = platform.trim().toLowerCase();
    if (p.contains('ios') || p.contains('apple') || p.contains('mac')) {
      return 'Apple';
    }
    if (p.contains('web') || p.contains('browser')) return 'Browser';
    if (p.contains('win') || p.contains('linux') || p.contains('desk')) {
      return 'Desktop';
    }
    return 'Android';
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    final devicePayload = {
      'platform': normalizePlatform(platform),
      'token': token,
      'allowNotification': true,
      'lastUsedAt': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      await _client.post(
        ApiEndpoints.userDevices,
        body: {
          'modelName': _roleProvider(),
          'devices': [devicePayload],
        },
      );
    } on ApiException {
      // If userDevices document already exists, append via PUT /userDevices.
      await _client.put(
        ApiEndpoints.userDevices,
        body: {
          'devices': [devicePayload],
        },
      );
    }
  }

  @override
  Future<List<AppNotification>> getNotifications({
    required NotificationAudience audience,
  }) => _localFeedStore.getNotifications(audience: audience);

  @override
  Future<AppNotification> pushNotification(AppNotification notification) =>
      _localFeedStore.pushNotification(notification);

  @override
  Future<void> markAsRead(String notificationId) =>
      _localFeedStore.markAsRead(notificationId);

  @override
  Future<void> markAllAsRead(NotificationAudience audience) =>
      _localFeedStore.markAllAsRead(audience);

  @override
  Future<void> deleteRead(NotificationAudience audience) =>
      _localFeedStore.deleteRead(audience);
}
