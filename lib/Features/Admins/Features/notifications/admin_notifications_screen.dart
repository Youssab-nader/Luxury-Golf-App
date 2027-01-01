import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';
import 'package:luxury_golf_app/Features/Notifications/Widgets/notification_feed_widget.dart';
import 'package:luxury_golf_app/core/Components/screen_header_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';

class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeaderWidget(
              mainText: 'Notifications',
              subText: 'Rental bookings, status updates & customer alerts',
              color: AppColors.blue155,
            ),
            Expanded(
              child: NotificationFeedWidget(
                audience: NotificationAudience.admin,
                onNotificationTap: (notification) {
                  if (notification.category == NotificationCategory.rent) {
                    context.pushNamed(AppRouts.adminRentRequests);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
