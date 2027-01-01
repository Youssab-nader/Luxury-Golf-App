import 'package:flutter/foundation.dart';
import 'package:luxury_golf_app/Features/Notifications/Data/mock_notification_repository.dart';
import 'package:luxury_golf_app/Features/Notifications/Data/notification_repository.dart';
import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

/// Shared notification state & dispatcher for both User Inbox and Admin alerts.
class NotificationController extends ChangeNotifier {
  NotificationController({NotificationRepository? repository})
    : _repository = repository ?? MockNotificationRepository.instance {
    refresh();
  }

  final NotificationRepository _repository;

  List<AppNotification> userNotifications = [];
  List<AppNotification> adminNotifications = [];

  int get unreadUserCount => userNotifications.where((n) => !n.isRead).length;

  int get unreadAdminCount => adminNotifications.where((n) => !n.isRead).length;

  Future<void> refresh() async {
    final results = await Future.wait([
      _repository.getNotifications(audience: NotificationAudience.user),
      _repository.getNotifications(audience: NotificationAudience.admin),
    ]);
    userNotifications = results[0];
    adminNotifications = results[1];
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    await _repository.markAsRead(notificationId);
    await refresh();
  }

  Future<void> markAllAsRead(NotificationAudience audience) async {
    await _repository.markAllAsRead(audience);
    await refresh();
  }

  Future<void> deleteRead(NotificationAudience audience) async {
    await _repository.deleteRead(audience);
    await refresh();
  }

  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    await _repository.registerDeviceToken(token: token, platform: platform);
  }

  /// Fired whenever a new rental booking is created (by User or Support).
  Future<void> notifyRentCreated(RentServiceModel req) async {
    final now = DateTime.now();
    await _repository.pushNotification(
      AppNotification(
        id: '',
        title:
            req.createdBySupport
                ? 'Booking Created & Approved — ${req.id}'
                : 'Booking Submitted — ${req.id}',
        body:
            req.createdBySupport
                ? 'Customer support created your rental for ${req.car.displayName}. Code: ${req.confirmationCode}.'
                : 'Your request for ${req.car.displayName} (${req.totalDays} days) is pending admin approval.',
        audience: NotificationAudience.user,
        category: NotificationCategory.rent,
        referenceId: req.id,
        status: req.status,
        createdAt: now,
      ),
    );
    await _repository.pushNotification(
      AppNotification(
        id: '',
        title:
            req.createdBySupport
                ? 'Support Rental Created — ${req.id}'
                : 'New Rental Request — ${req.id}',
        body:
            '${req.customerName} booked ${req.car.displayName} (${req.car.id}) at ${req.location}.',
        audience: NotificationAudience.admin,
        category: NotificationCategory.rent,
        referenceId: req.id,
        status: req.status,
        createdAt: now,
      ),
    );
    await refresh();
  }

  /// Fired whenever a rental status transitions (approve, reject, start, complete, cancel).
  Future<void> notifyRentStatusChanged(RentServiceModel req) async {
    final now = DateTime.now();
    String userTitle;
    String userBody;
    String adminTitle;
    String adminBody;

    switch (req.status) {
      case ServiceRequestStatus.approved:
        userTitle = 'Rental Approved — ${req.id}';
        userBody =
            'Your ${req.car.displayName} rental is approved! Pickup at ${req.pickupTime}. Code: ${req.confirmationCode}.';
        adminTitle = 'Rental Approved — ${req.id}';
        adminBody =
            '${req.customerName}’s booking for ${req.car.id} was marked Approved.';
        break;
      case ServiceRequestStatus.inService:
        userTitle = 'Rental Started — ${req.id}';
        userBody =
            'Your ${req.car.displayName} is now In Service (${req.remainingDays} days remaining).';
        adminTitle = 'Rental Started — ${req.id}';
        adminBody =
            '${req.car.id} is now In Service with ${req.customerName}.';
        break;
      case ServiceRequestStatus.completed:
        userTitle = 'Rental Completed — ${req.id}';
        userBody =
            'Hope you enjoyed ${req.car.displayName}! Tap to rate your experience.';
        adminTitle = 'Rental Completed — ${req.id}';
        adminBody =
            '${req.customerName}’s rental (${req.id}) is completed.';
        break;
      case ServiceRequestStatus.rejected:
        final reason =
            (req.rejectionReason != null && req.rejectionReason!.isNotEmpty)
                ? ' Reason: ${req.rejectionReason}'
                : '';
        userTitle = 'Rental Rejected — ${req.id}';
        userBody = 'Your request for ${req.car.displayName} was rejected.$reason';
        adminTitle = 'Rental Rejected — ${req.id}';
        adminBody =
            '${req.customerName}’s request (${req.id}) was rejected.$reason';
        break;
      case ServiceRequestStatus.cancelled:
        userTitle = 'Rental Cancelled — ${req.id}';
        userBody = 'Your booking request ${req.id} has been cancelled.';
        adminTitle = 'Customer Cancelled Rental — ${req.id}';
        adminBody =
            '${req.customerName} cancelled pending request ${req.id} (${req.car.id}).';
        break;
      case ServiceRequestStatus.pending:
        userTitle = 'Rental Pending — ${req.id}';
        userBody = 'Your request ${req.id} is pending review.';
        adminTitle = 'Rental Pending — ${req.id}';
        adminBody = '${req.id} is back to pending review.';
        break;
    }

    await _repository.pushNotification(
      AppNotification(
        id: '',
        title: userTitle,
        body: userBody,
        audience: NotificationAudience.user,
        category: NotificationCategory.rent,
        referenceId: req.id,
        status: req.status,
        createdAt: now,
      ),
    );
    await _repository.pushNotification(
      AppNotification(
        id: '',
        title: adminTitle,
        body: adminBody,
        audience: NotificationAudience.admin,
        category: NotificationCategory.rent,
        referenceId: req.id,
        status: req.status,
        createdAt: now,
      ),
    );
    await refresh();
  }

  /// Fired when a customer submits an issue report during an active rental.
  Future<void> notifyRentProblemReported({
    required RentServiceModel req,
    required String description,
  }) async {
    final now = DateTime.now();
    await _repository.pushNotification(
      AppNotification(
        id: '',
        title: 'Issue Report Received — ${req.id}',
        body: 'Our support team received your report: "$description".',
        audience: NotificationAudience.user,
        category: NotificationCategory.rent,
        referenceId: req.id,
        status: req.status,
        createdAt: now,
      ),
    );
    await _repository.pushNotification(
      AppNotification(
        id: '',
        title: 'Urgent: Customer Issue — ${req.id}',
        body:
            '${req.customerName} reported an issue on ${req.car.id}: "$description".',
        audience: NotificationAudience.admin,
        category: NotificationCategory.rent,
        referenceId: req.id,
        status: req.status,
        createdAt: now,
      ),
    );
    await refresh();
  }

  /// Fired when a customer rates a completed rental.
  Future<void> notifyRentRated({
    required RentServiceModel req,
    required double rating,
    String? comment,
  }) async {
    final extra =
        (comment != null && comment.trim().isNotEmpty) ? ' — "$comment"' : '';
    await _repository.pushNotification(
      AppNotification(
        id: '',
        title: 'New Rental Rating — ${req.id}',
        body:
            '${req.customerName} rated ${req.car.displayName} ${rating.toStringAsFixed(1)}/5$extra',
        audience: NotificationAudience.admin,
        category: NotificationCategory.rent,
        referenceId: req.id,
        status: req.status,
        createdAt: DateTime.now(),
      ),
    );
    await refresh();
  }
}
