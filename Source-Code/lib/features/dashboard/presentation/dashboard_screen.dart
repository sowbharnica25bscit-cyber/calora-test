import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/constants/callora_features.dart';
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

/// Main operational dashboard aggregating SOS access, community status,
/// active alerts, pinned notices, and emergency contacts.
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
                      'SOS assistance requested at ${controller.currentUser.unitLabel}',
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
    final activeAlerts = controller.alerts
        .where((a) => a.status != AlertStatus.resolved)
        .toList();
    final pinnedAnnouncement = controller.announcements.first;

    return ListView(
      padding: CalloraSpacing.screenPadding,
      children: [
        CalloraSosButton(
          onPressed: () => _confirmQuickSos(context),
        ),
        const SizedBox(height: CalloraSpacing.md),
        CalloraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${user.fullName}',
                          style: context.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${community.zoneLabel} • Code ${community.inviteCode}',
                          style: context.textTheme.bodyMedium,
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
                children: [
                  CalloraToneChip(
                    label: '${community.memberCount} members',
                    icon: CalloraIcons.community,
                    tone: CalloraTone.primary,
                  ),
                  CalloraToneChip(
                    label: '${community.activeCoordinatorCount} coordinators',
                    icon: CalloraIcons.verified,
                    tone: CalloraTone.info,
                  ),
                  CalloraToneChip(
                    label: user.availability.label,
                    icon: CalloraIcons.checkCircle,
                    tone: user.availability == AvailabilityStatus.available
                        ? CalloraTone.success
                        : CalloraTone.warning,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        CalloraStatusBanner(
          title: location.isActive
              ? 'Location Sharing On (${location.precision.label})'
              : 'Location Sharing Paused',
          subtitle: location.isActive
              ? '${location.zoneLabel} • ${location.expiresInLabel}'
              : 'Zone and beacon sharing disabled until toggled or SOS triggered.',
          icon: location.isActive
              ? CalloraIcons.locationOn
              : CalloraIcons.locationOff,
          tone: location.isActive ? CalloraTone.success : CalloraTone.warning,
          trailing: Switch(
            value: location.isActive,
            onChanged: (_) => controller.toggleLocationSharing(),
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Active Alerts',
                value: '${activeAlerts.length}',
                icon: CalloraIcons.alerts,
                toneColor: activeAlerts.isNotEmpty
                    ? colors.emergency
                    : colors.success,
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
                label: 'Bulletins',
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
          title: 'Priority Emergency Contacts',
          actionLabel: 'All Contacts',
          onAction: () => onNavigateTab(CalloraTab.contacts),
        ),
        const SizedBox(height: CalloraSpacing.xs),
        ...primaryContacts.map(
          (contact) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
            child: CalloraCard(
              onTap: () => onNavigateTab(CalloraTab.contacts),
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
        const SizedBox(height: CalloraSpacing.md),
        _SectionHeader(
          title: 'Latest Community Activity',
          actionLabel: 'View Alerts',
          onAction: () => onNavigateTab(CalloraTab.alerts),
        ),
        const SizedBox(height: CalloraSpacing.xs),
        if (activeAlerts.isNotEmpty)
          CalloraCard(
            accentColor: colors.warning,
            onTap: () => onNavigateTab(CalloraTab.alerts),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CalloraSeverityBadge(severity: activeAlerts.first.severity),
                    const Spacer(),
                    Text(
                      activeAlerts.first.createdAtLabel,
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: CalloraSpacing.xs),
                Text(
                  activeAlerts.first.title,
                  style: context.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  activeAlerts.first.description,
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        const SizedBox(height: CalloraSpacing.xs),
        CalloraCard(
          onTap: () => onNavigateTab(CalloraTab.community),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CalloraIconBadge(
                icon: CalloraIcons.announcement,
                backgroundColor: colors.secondaryContainer,
                foregroundColor: colors.onSecondaryContainer,
              ),
              const SizedBox(width: CalloraSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pinnedAnnouncement.title,
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pinnedAnnouncement.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.lg),
        Text(
          'Callora Modules',
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: CalloraSpacing.xs),
        Wrap(
          spacing: CalloraSpacing.xs,
          runSpacing: CalloraSpacing.xs,
          children: CalloraFeatures.all.map((feature) {
            final locked = feature.requiredPermission != null &&
                !controller.hasPermission(feature.requiredPermission!);
            return CalloraToneChip(
              label: locked ? '${feature.title} (View)' : feature.title,
              icon: locked ? Icons.visibility_outlined : CalloraIcons.verified,
              tone: locked ? CalloraTone.warning : CalloraTone.primary,
            );
          }).toList(),
        ),
      ],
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
