import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../core/theme/callora_typography.dart';
import '../../../domain/models/alert_item.dart';
import '../../../domain/models/location_share.dart';
import '../../../domain/models/member_profile.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Phase 10: Main community dashboard aggregating announcements, recent alerts,
/// emergency contacts, live member status, and quick actions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final AppSessionController controller;
  final ValueChanged<CalloraTab> onNavigateTab;

  void _confirmQuickSos(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Trigger Emergency SOS?'),
          content: Text(
            'This sends a Critical SOS alert to ${controller.activeCommunity.name} coordinators and enables your Exact Beacon if emergency override is on.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: context.calloraColors.emergency,
                foregroundColor: context.calloraColors.onEmergency,
              ),
              onPressed: () {
                controller.broadcastAlert(
                  title:
                      'SOS assistance requested at ${controller.currentUser.addressOrNeighborhood}',
                  description:
                      'Immediate resident check-in requested via Quick SOS.',
                  severity: AlertSeverity.critical,
                  includeExactBeacon: true,
                );
                Navigator.of(dialogContext).pop();
                onNavigateTab(CalloraTab.alerts);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Critical SOS alert broadcast to responders.'),
                  ),
                );
              },
              child: const Text('Send SOS'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final community = controller.activeCommunity;
    final user = controller.currentUser;
    final location = controller.locationShare;
    final primaryContacts =
        controller.contacts.where((c) => c.isPrimary).take(3).toList();
    final recentAlerts = controller.alerts.take(2).toList();
    final activeAlertCount = controller.activeAlertCount;
    final topAnnouncements = [...controller.announcements]
      ..sort((a, b) => (b.isPinned ? 1 : 0) - (a.isPinned ? 1 : 0));
    final visibleAnnouncements = topAnnouncements.take(2).toList();

    final availableMembers = controller.members
        .where(
          (m) =>
              m.availability == AvailabilityStatus.available ||
              m.availability == AvailabilityStatus.onDuty,
        )
        .length;

    return ListView(
      padding: CalloraSpacing.screenPadding,
      children: [
        CalloraSosButton(
          onPressed: () => _confirmQuickSos(context),
        ),
        const SizedBox(height: CalloraSpacing.md),
        Text('Quick Actions', style: context.textTheme.titleMedium),
        const SizedBox(height: CalloraSpacing.xs),
        Wrap(
          spacing: CalloraSpacing.xs,
          runSpacing: CalloraSpacing.xs,
          children: [
            _QuickActionButton(
              icon: CalloraIcons.alerts,
              label: 'Post Alert',
              onTap: () => onNavigateTab(CalloraTab.alerts),
            ),
            _QuickActionButton(
              icon: location.isActive
                  ? CalloraIcons.locationOn
                  : CalloraIcons.locationOff,
              label: location.isActive ? 'Pause Location' : 'Share Location',
              onTap: controller.toggleLocationSharing,
            ),
            _QuickActionButton(
              icon: CalloraIcons.contacts,
              label: 'Emergency Call',
              onTap: () => onNavigateTab(CalloraTab.contacts),
            ),
            _QuickActionButton(
              icon: CalloraIcons.profile,
              label: 'Edit Profile',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
            ),
            _QuickActionButton(
              icon: CalloraIcons.community,
              label: 'Switch Hub',
              onTap: () => Navigator.of(context)
                  .pushNamed(AppRoutes.communityOnboarding),
            ),
            _QuickActionButton(
              icon: Icons.forum_outlined,
              label: 'Messages',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.messages),
            ),
            _QuickActionButton(
              icon: Icons.map_outlined,
              label: 'Safety Map',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.map),
            ),
            _QuickActionButton(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Admin Tools',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.admin),
            ),
            _QuickActionButton(
              icon: Icons.offline_pin_outlined,
              label: 'Offline Cache',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.offline),
            ),
          ],
        ),
        const SizedBox(height: CalloraSpacing.md),
        CalloraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CalloraMemberAvatar(member: user, radius: 24),
                  const SizedBox(width: CalloraSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Member Status • ${user.fullName}',
                          style: context.textTheme.titleMedium,
                        ),
                        Text(
                          '${community.name} (${community.inviteCode}) • ${user.addressOrNeighborhood}',
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  CalloraRoleBadge(role: user.role),
                ],
              ),
              const SizedBox(height: CalloraSpacing.sm),
              Wrap(
                spacing: CalloraSpacing.xs,
                runSpacing: CalloraSpacing.xs,
                children: AvailabilityStatus.values.map((status) {
                  return CalloraFilterChip(
                    label: status.label,
                    selected: user.availability == status,
                    onSelected: () => controller.updateAvailability(status),
                  );
                }).toList(),
              ),
              const SizedBox(height: CalloraSpacing.sm),
              Wrap(
                spacing: CalloraSpacing.xs,
                runSpacing: CalloraSpacing.xs,
                children: [
                  CalloraToneChip(
                    label: '$availableMembers ready neighbors',
                    icon: CalloraIcons.checkCircle,
                    tone: CalloraTone.success,
                  ),
                  CalloraToneChip(
                    label: '${community.memberCount} total members',
                    icon: CalloraIcons.community,
                    tone: CalloraTone.primary,
                  ),
                  CalloraToneChip(
                    label: location.isActive
                        ? '${location.precision.label} On'
                        : 'Location Paused',
                    icon: location.isActive
                        ? CalloraIcons.locationOn
                        : CalloraIcons.locationOff,
                    tone: location.isActive
                        ? CalloraTone.info
                        : CalloraTone.warning,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Active Alerts',
                value: '$activeAlertCount',
                icon: CalloraIcons.alerts,
                toneColor:
                    activeAlertCount > 0 ? colors.emergency : colors.success,
                onTap: () => onNavigateTab(CalloraTab.alerts),
              ),
            ),
            const SizedBox(width: CalloraSpacing.sm),
            Expanded(
              child: _MetricCard(
                label: 'ICE Contacts',
                value: '${controller.contacts.length}',
                icon: CalloraIcons.contacts,
                toneColor: colors.primary,
                onTap: () => onNavigateTab(CalloraTab.contacts),
              ),
            ),
            const SizedBox(width: CalloraSpacing.sm),
            Expanded(
              child: _MetricCard(
                label: 'Announcements',
                value: '${controller.announcements.length}',
                icon: CalloraIcons.announcement,
                toneColor: colors.secondary,
                onTap: () => onNavigateTab(CalloraTab.community),
              ),
            ),
          ],
        ),
        const SizedBox(height: CalloraSpacing.lg),
        _SectionHeader(
          title: 'Community Announcements',
          actionLabel: 'All Notices',
          onAction: () => onNavigateTab(CalloraTab.community),
        ),
        const SizedBox(height: CalloraSpacing.xs),
        ...visibleAnnouncements.map(
          (notice) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
            child: CalloraCard(
              accentColor: notice.isPinned ? colors.primary : null,
              onTap: () => onNavigateTab(CalloraTab.community),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CalloraIconBadge(
                    icon: CalloraIcons.forAnnouncementCategory(notice.category),
                    backgroundColor: colors.secondaryContainer,
                    foregroundColor: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: CalloraSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notice.title,
                                style: context.textTheme.titleSmall,
                              ),
                            ),
                            if (notice.isPinned)
                              Icon(
                                CalloraIcons.pin,
                                size: 16,
                                color: colors.primary,
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          notice.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${notice.authorName} • ${notice.publishedLabel}',
                          style: context.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        _SectionHeader(
          title: 'Recent Alerts',
          actionLabel: 'All Alerts',
          onAction: () => onNavigateTab(CalloraTab.alerts),
        ),
        const SizedBox(height: CalloraSpacing.xs),
        ...recentAlerts.map(
          (alert) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
            child: CalloraCard(
              accentColor: switch (alert.severity) {
                AlertSeverity.critical => colors.emergency,
                AlertSeverity.urgent => colors.warning,
                AlertSeverity.advisory => colors.info,
              },
              onTap: () => onNavigateTab(CalloraTab.alerts),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CalloraSeverityBadge(severity: alert.severity),
                      const SizedBox(width: CalloraSpacing.xs),
                      CalloraToneChip(
                        label: alert.status.label,
                        tone: alert.status == AlertStatus.resolved
                            ? CalloraTone.success
                            : CalloraTone.primary,
                      ),
                      const Spacer(),
                      Text(
                        alert.createdAtLabel,
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: CalloraSpacing.xs),
                  Text(alert.title, style: context.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(alert.description, style: context.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        _SectionHeader(
          title: 'Emergency Contacts',
          actionLabel: 'All Contacts',
          onAction: () => onNavigateTab(CalloraTab.contacts),
        ),
        const SizedBox(height: CalloraSpacing.xs),
        ...primaryContacts.map(
          (contact) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
            child: CalloraCard(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Ready to dial ${contact.name} (${contact.phone})',
                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  CalloraIconBadge(
                    icon: CalloraIcons.forContactCategory(contact.category),
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: CalloraSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(contact.name, style: context.textTheme.titleSmall),
                        Text(
                          contact.roleOrService,
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    contact.phone,
                    style: CalloraTypography.tabularNumeric(
                      context.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CalloraButton(
      label: label,
      icon: icon,
      variant: CalloraButtonVariant.tonal,
      onPressed: onTap,
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.toneColor,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color toneColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CalloraCard(
      onTap: onTap,
      padding: const EdgeInsets.all(CalloraSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: toneColor, size: 20),
          const SizedBox(height: CalloraSpacing.xs),
          Text(
            value,
            style: CalloraTypography.tabularNumeric(
              context.textTheme.headlineMedium,
            ),
          ),
          Text(
            label,
            style: context.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: context.textTheme.titleMedium)),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}
