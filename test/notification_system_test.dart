import 'package:flutter_test/flutter_test.dart';
import 'package:luxury_golf_app/Features/Notifications/Controllers/notification_controller.dart';
import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

void main() {
  test('Rent events notify both User and Admin properly', () async {
    final notifications = NotificationController();
    final rent = RentController(notifications: notifications);
    await rent.refreshAll();
    await notifications.refresh();

    final initialUserCount = notifications.userNotifications.length;
    final initialAdminCount = notifications.adminNotifications.length;

    final car = rent.allFleetCars.firstWhere((c) => c.isAvailable);
    final start = DateTime.now().add(const Duration(days: 60));
    final end = start.add(const Duration(days: 2));

    // 1. Booking created -> notifies User AND Admin
    rent.selectCar(car);
    await rent.setRentalPeriod(start: start, end: end);
    final req = await rent.submitBooking(
      customerId: 'CUST-NTF',
      customerName: 'Notif Tester',
      customerPhone: '01055556666',
      location: 'El Gouna',
    );
    expect(notifications.userNotifications.length, initialUserCount + 1);
    expect(notifications.adminNotifications.length, initialAdminCount + 1);
    expect(notifications.userNotifications.first.referenceId, req.id);
    expect(notifications.adminNotifications.first.referenceId, req.id);

    // 2. Status changed to Approved -> notifies User AND Admin
    await rent.updateStatus(
      requestId: req.id,
      status: ServiceRequestStatus.approved,
    );
    expect(notifications.userNotifications.first.status, ServiceRequestStatus.approved);
    expect(notifications.adminNotifications.first.status, ServiceRequestStatus.approved);

    // 3. Problem reported -> notifies User AND Admin
    await rent.reportProblem(requestId: req.id, description: 'Low tire pressure');
    expect(
      notifications.adminNotifications.first.title.contains('Urgent'),
      true,
    );

    // 4. Mark all read & delete read
    await notifications.markAllAsRead(NotificationAudience.user);
    expect(notifications.unreadUserCount, 0);
    await notifications.deleteRead(NotificationAudience.user);
    expect(notifications.userNotifications, isEmpty);
  });
}
