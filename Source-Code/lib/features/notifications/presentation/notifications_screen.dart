import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/models/push_notification_item.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Phase 15: Push Notifications inbox & category preferences covering emergency
/// alerts, announcements, group messages, invitations, and account activity.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategory? _selectedCategory;

  IconData _iconForCategory(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.emergencyAlert:
        return CalloraIcons.alerts;
      case NotificationCategory.announcement:
        return CalloraIcons.announcement;
      case NotificationCategory.groupMessage:
        return CalloraIcons.community;
      case NotificationCategory.invitation:
        return Icons.mail_outline_rounded;
      case NotificationCategory.accountActivity:
        return Icons.security_outlined;
    }
  }

  CalloraTone _toneForCategory(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.emergencyAlert:
        return CalloraTone.emergency;
      case NotificationCategory.announcement:
        return CalloraTone.warning;
      case NotificationCategory.groupMessage:
        return CalloraTone.info;
      case NotificationCategory.invitation:
        return CalloraTone.primary;
      case NotificationCategory.accountActivity:
        return CalloraTone.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final prefs = widget.controller.notificationPreferences;
        final unreadCount = widget.controller.unreadNotificationCount;
        final items = widget.controller.notifications.where((n) {
          if (_selectedCategory == null) return true;
          return n.category == _selectedCategory;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Push Notifications'),
            actions: [
              if (unreadCount > 0)
                TextButton(
                  onPressed: widget.controller.markAllNotificationsRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Push Channel Preferences',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Choose which Callora events trigger device push notifications.',
                      style: context.textTheme.bodySmall,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Emergency Alerts'),
                      value: prefs.emergencyAlerts,
                      onChanged: (v) =>
                          widget.controller.updateNotificationPreferences(
                        prefs.copyWith(emergencyAlerts: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Community Announcements'),
                      value: prefs.announcements,
                      onChanged: (v) =>
                          widget.controller.updateNotificationPreferences(
                        prefs.copyWith(announcements: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Group Messages'),
                      value: prefs.groupMessages,
                      onChanged: (v) =>
                          widget.controller.updateNotificationPreferences(
                        prefs.copyWith(groupMessages: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Invitations'),
                      value: prefs.invitations,
                      onChanged: (v) =>
                          widget.controller.updateNotificationPreferences(
                        prefs.copyWith(invitations: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Account Activity'),
                      value: prefs.accountActivity,
                      onChanged: (v) =>
                          widget.controller.updateNotificationPreferences(
                        prefs.copyWith(accountActivity: v),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Simulate Push Delivery',
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      runSpacing: CalloraSpacing.xs,
                      children: NotificationCategory.values.map((cat) {
                        return CalloraButton(
                          label: cat.label,
                          icon: _iconForCategory(cat),
                          variant: CalloraButtonVariant.tonal,
                          onPressed: () {
                            widget.controller.sendSimulatedNotification(cat);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  prefs.isEnabled(cat)
                                      ? 'Push delivered for ${cat.label}'
                                      : '${cat.label} channel is muted',
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    CalloraFilterChip(
                      label: 'All ($unreadCount unread)',
                      selected: _selectedCategory == null,
                      onSelected: () =>
                          setState(() => _selectedCategory = null),
                    ),
                    const SizedBox(width: CalloraSpacing.xs),
                    ...NotificationCategory.values.map(
                      (cat) => Padding(
                        padding:
                            const EdgeInsets.only(right: CalloraSpacing.xs),
                        child: CalloraFilterChip(
                          label: cat.label,
                          selected: _selectedCategory == cat,
                          onSelected: () =>
                              setState(() => _selectedCategory = cat),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              ...items.map((item) {
                final tone = _toneForCategory(item.category);
                return Padding(
                  padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
                  child: CalloraCard(
                    accentColor: item.isRead
                        ? null
                        : context.calloraColors.primary,
                    onTap: () =>
                        widget.controller.markNotificationRead(item.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CalloraToneChip(
                              label: item.category.label,
                              icon: _iconForCategory(item.category),
                              tone: tone,
                            ),
                            const Spacer(),
                            if (!item.isRead)
                              const CalloraToneChip(
                                label: 'New',
                                tone: CalloraTone.emergency,
                              ),
                            const SizedBox(width: CalloraSpacing.xs),
                            Text(
                              item.timestampLabel,
                              style: context.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: CalloraSpacing.xs),
                        Text(item.title, style: context.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(item.body, style: context.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
