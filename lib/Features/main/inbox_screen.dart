import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';
import 'package:luxury_golf_app/Features/Notifications/Widgets/notification_feed_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
          child: Text(
            'Inbox',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.blue101,
            ),
          ),
        ),
        Expanded(
          child: NotificationFeedWidget(
            audience: NotificationAudience.user,
            onNotificationTap: (notification) {
              if (notification.category == NotificationCategory.rent) {
                if (notification.status != null &&
                    notification.status!.isHistory) {
                  context.pushNamed(AppRouts.rentHistory);
                } else {
                  context.pushNamed(AppRouts.rentPendingServices);
                }
              }
            },
          ),
        ),
      ],
    );
  }
}
