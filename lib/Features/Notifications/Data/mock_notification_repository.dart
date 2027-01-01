import 'package:luxury_golf_app/Features/Notifications/Data/notification_repository.dart';
import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository._internal() {
    _seed();
  }

  static final MockNotificationRepository instance =
      MockNotificationRepository._internal();

  final List<AppNotification> _items = [];
  int _nextId = 10;
  String? registeredDeviceToken;

  void _seed() {
    if (_items.isNotEmpty) return;
    final now = DateTime.now();
    _items.addAll([
      AppNotification(
        id: 'NTF-001',
        title: 'Rental In Service — RNT-2026-012',
        body:
            'Your Club Car Precedent Limo is active now. You can report any issue during the rental period.',
        audience: NotificationAudience.user,
        category: NotificationCategory.rent,
        referenceId: 'RNT-2026-012',
        status: ServiceRequestStatus.inService,
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 45)),
      ),
      AppNotification(
        id: 'NTF-002',
        title: 'New Rental Request — RNT-2026-011',
        body:
            'Ahmed Hassan requested Club Car Onward 4-Seater at Marassi, Sahel. Awaiting admin review.',
        audience: NotificationAudience.admin,
        category: NotificationCategory.rent,
        referenceId: 'RNT-2026-011',
        status: ServiceRequestStatus.pending,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'NTF-003',
        title: 'Booking Approved — RNT-2026-010',
        body:
            'Sarah Mitchell’s rental (Wind Cruiser 6S) was approved by customer support.',
        audience: NotificationAudience.both,
        category: NotificationCategory.rent,
        referenceId: 'RNT-2026-010',
        status: ServiceRequestStatus.approved,
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      AppNotification(
        id: 'NTF-004',
        title: 'Rental Completed — RNT-2026-008',
        body:
            'Your Yamaha Drive2 Fleet rental is complete. Tap to leave a rating!',
        audience: NotificationAudience.user,
        category: NotificationCategory.rent,
        referenceId: 'RNT-2026-008',
        status: ServiceRequestStatus.completed,
        isRead: false,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ]);
  }

  @override
  Future<List<AppNotification>> getNotifications({
    required NotificationAudience audience,
  }) async {
    return _items.where((n) => n.matchesAudience(audience)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<AppNotification> pushNotification(AppNotification notification) async {
    final withId =
        notification.id.isEmpty
            ? notification.copyWith(
              id: 'NTF-${(_nextId++).toString().padLeft(3, '0')}',
            )
            : notification;
    _items.insert(0, withId);
    return withId;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final idx = _items.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead(NotificationAudience audience) async {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].matchesAudience(audience)) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
  }

  @override
  Future<void> deleteRead(NotificationAudience audience) async {
    _items.removeWhere((n) => n.matchesAudience(audience) && n.isRead);
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    registeredDeviceToken = '$platform:$token';
  }
}
