/// Categories for Callora push notifications (Phase 15).
enum NotificationCategory {
  emergencyAlert,
  announcement,
  groupMessage,
  invitation,
  accountActivity,
}

extension NotificationCategoryX on NotificationCategory {
  String get label {
    switch (this) {
      case NotificationCategory.emergencyAlert:
        return 'Emergency Alerts';
      case NotificationCategory.announcement:
        return 'Announcements';
      case NotificationCategory.groupMessage:
        return 'Group Messages';
      case NotificationCategory.invitation:
        return 'Invitations';
      case NotificationCategory.accountActivity:
        return 'Account Activity';
    }
  }
}

/// User push notification delivery preferences per category.
class PushNotificationPreferences {
  const PushNotificationPreferences({
    this.emergencyAlerts = true,
    this.announcements = true,
    this.groupMessages = true,
    this.invitations = true,
    this.accountActivity = true,
  });

  final bool emergencyAlerts;
  final bool announcements;
  final bool groupMessages;
  final bool invitations;
  final bool accountActivity;

  bool isEnabled(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.emergencyAlert:
        return emergencyAlerts;
      case NotificationCategory.announcement:
        return announcements;
      case NotificationCategory.groupMessage:
        return groupMessages;
      case NotificationCategory.invitation:
        return invitations;
      case NotificationCategory.accountActivity:
        return accountActivity;
    }
  }

  PushNotificationPreferences copyWith({
    bool? emergencyAlerts,
    bool? announcements,
    bool? groupMessages,
    bool? invitations,
    bool? accountActivity,
  }) {
    return PushNotificationPreferences(
      emergencyAlerts: emergencyAlerts ?? this.emergencyAlerts,
      announcements: announcements ?? this.announcements,
      groupMessages: groupMessages ?? this.groupMessages,
      invitations: invitations ?? this.invitations,
      accountActivity: accountActivity ?? this.accountActivity,
    );
  }
}

/// Represents a delivered push notification inside Callora's inbox.
class PushNotificationItem {
  const PushNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timestampLabel,
    this.isRead = false,
    this.targetRoute = '/dashboard',
  });

  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final String timestampLabel;
  final bool isRead;
  final String targetRoute;

  PushNotificationItem copyWith({bool? isRead}) {
    return PushNotificationItem(
      id: id,
      title: title,
      body: body,
      category: category,
      timestampLabel: timestampLabel,
      isRead: isRead ?? this.isRead,
      targetRoute: targetRoute,
    );
  }
}
