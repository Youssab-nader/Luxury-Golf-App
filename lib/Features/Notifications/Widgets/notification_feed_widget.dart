import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_golf_app/Features/Notifications/Controllers/notification_controller.dart';
import 'package:luxury_golf_app/Features/Notifications/Models/notification_model.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:provider/provider.dart';

class NotificationFeedWidget extends StatefulWidget {
  final NotificationAudience audience;
  final ValueChanged<AppNotification> onNotificationTap;

  const NotificationFeedWidget({
    super.key,
    required this.audience,
    required this.onNotificationTap,
  });

  @override
  State<NotificationFeedWidget> createState() => _NotificationFeedWidgetState();
}

class _NotificationFeedWidgetState extends State<NotificationFeedWidget> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NotificationController>();
    final rawItems =
        widget.audience == NotificationAudience.admin
            ? controller.adminNotifications
            : controller.userNotifications;

    final items = rawItems.where((n) {
      if (_selectedFilter == 'all') return true;
      if (_selectedFilter == 'unread') return !n.isRead;
      return n.status?.apiValue == _selectedFilter;
    }).toList();

    final hasUnread = rawItems.any((n) => !n.isRead);
    final hasRead = rawItems.any((n) => n.isRead);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed:
                    hasUnread
                        ? () => controller.markAllAsRead(widget.audience)
                        : null,
                icon: Icon(Icons.done_all_rounded, size: 16.r),
                label: const Text('Mark all read'),
              ),
              TextButton.icon(
                onPressed:
                    hasRead
                        ? () => controller.deleteRead(widget.audience)
                        : null,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.redE70,
                ),
                icon: Icon(Icons.delete_outline_rounded, size: 16.r),
                label: const Text('Delete read'),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
          child: Row(
            children: [
              _FilterPill('All', 'all', _selectedFilter, _setFilter),
              _FilterPill(
                'Unread',
                'unread',
                _selectedFilter,
                _setFilter,
              ),
              _FilterPill(
                'Pending',
                ServiceRequestStatus.pending.apiValue,
                _selectedFilter,
                _setFilter,
              ),
              _FilterPill(
                'Approved',
                ServiceRequestStatus.approved.apiValue,
                _selectedFilter,
                _setFilter,
              ),
              _FilterPill(
                'In Service',
                ServiceRequestStatus.inService.apiValue,
                _selectedFilter,
                _setFilter,
              ),
              _FilterPill(
                'Completed',
                ServiceRequestStatus.completed.apiValue,
                _selectedFilter,
                _setFilter,
              ),
              _FilterPill(
                'Rejected',
                ServiceRequestStatus.rejected.apiValue,
                _selectedFilter,
                _setFilter,
              ),
            ],
          ),
        ),
        Expanded(
          child:
              items.isEmpty
                  ? const RentEmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'No notifications',
                    subtitle:
                        'You will be notified whenever a rental is submitted, updated, cancelled, or reported.',
                  )
                  : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final n = items[index];
                      return _NotificationCard(
                        notification: n,
                        onTap: () async {
                          if (!n.isRead) {
                            await controller.markAsRead(n.id);
                          }
                          widget.onNotificationTap(n);
                        },
                      );
                    },
                  ),
        ),
      ],
    );
  }

  void _setFilter(String key) => setState(() => _selectedFilter = key);
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: unread ? AppColors.blueEFF : AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: unread ? AppColors.blueBED : AppColors.greyE5E,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color:
                    notification.category == NotificationCategory.rent
                        ? AppColors.greenECF
                        : AppColors.blueE7F,
                shape: BoxShape.circle,
              ),
              child: Icon(
                notification.category == NotificationCategory.rent
                    ? Icons.electric_car_rounded
                    : Icons.notifications_rounded,
                color:
                    notification.category == NotificationCategory.rent
                        ? AppColors.green007
                        : AppColors.blue144,
                size: 20.r,
              ),
            ),
            const WidthSpacing(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight:
                                unread ? FontWeight.w800 : FontWeight.w600,
                            color: AppColors.blue101,
                          ),
                        ),
                      ),
                      if (unread)
                        Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(
                            color: AppColors.blue155,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const HightSpacing(hight: 4),
                  Text(
                    notification.body,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.grey4A5,
                    ),
                  ),
                  const HightSpacing(hight: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatRelative(notification.createdAt),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.grey6A7,
                        ),
                      ),
                      if (notification.status != null)
                        StatusBadge(status: notification.status!),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRelative(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onTap;

  const _FilterPill(this.label, this.value, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: InkWell(
        borderRadius: BorderRadius.circular(999.r),
        onTap: () => onTap(value),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.blue144 : AppColors.greyF3F4,
            borderRadius: BorderRadius.circular(999.r),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.white : AppColors.grey4A5,
            ),
          ),
        ),
      ),
    );
  }
}
