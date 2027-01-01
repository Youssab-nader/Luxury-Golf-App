import 'package:luxury_golf_app/core/Models/states_enum.dart';

enum NotificationAudience {
  user('user'),
  admin('admin'),
  both('both');

  final String apiValue;
  const NotificationAudience(this.apiValue);

  static NotificationAudience fromApi(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final a in values) {
      if (a.apiValue == normalized || a.name.toLowerCase() == normalized) {
        return a;
      }
    }
    return NotificationAudience.both;
  }
}

enum NotificationCategory {
  rent('rent'),
  fix('fix'),
  system('system');

  final String apiValue;
  const NotificationCategory(this.apiValue);

  static NotificationCategory fromApi(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final c in values) {
      if (c.apiValue == normalized || c.name.toLowerCase() == normalized) {
        return c;
      }
    }
    return NotificationCategory.system;
  }
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationAudience audience;
  final NotificationCategory category;
  final String? referenceId;
  final ServiceRequestStatus? status;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.category,
    this.referenceId,
    this.status,
    this.isRead = false,
    required this.createdAt,
  });

  bool matchesAudience(NotificationAudience target) =>
      audience == target || audience == NotificationAudience.both;

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    NotificationAudience? audience,
    NotificationCategory? category,
    String? referenceId,
    ServiceRequestStatus? status,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      audience: audience ?? this.audience,
      category: category ?? this.category,
      referenceId: referenceId ?? this.referenceId,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'audience': audience.apiValue,
    'category': category.apiValue,
    'reference_id': referenceId,
    'status': status?.apiValue,
    'is_read': isRead,
    'created_at': createdAt.toIso8601String(),
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      audience: NotificationAudience.fromApi(json['audience']?.toString()),
      category: NotificationCategory.fromApi(json['category']?.toString()),
      referenceId: json['reference_id']?.toString(),
      status:
          json['status'] != null
              ? ServiceRequestStatus.fromApi(json['status']?.toString())
              : null,
      isRead: json['is_read'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
