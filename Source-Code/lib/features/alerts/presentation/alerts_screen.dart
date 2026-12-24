import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/models/alert_item.dart';
import '../../../domain/models/location_share.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Community alerts feed, alert broadcast composer, and live location-sharing controls.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  AlertSeverity? _severityFilter;

  void _openBroadcastSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final canBroadcastAll =
        widget.controller.hasPermission(RolePermission.broadcastCriticalAlert);
    var severity =
        canBroadcastAll ? AlertSeverity.urgent : AlertSeverity.critical;
    var shareExactBeacon = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: CalloraSpacing.md,
                right: CalloraSpacing.md,
                top: CalloraSpacing.md,
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom +
                    CalloraSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    canBroadcastAll
                        ? 'Broadcast Community Alert'
                        : 'Send Personal SOS Alert',
                    style: context.textTheme.titleLarge,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Alert Summary',
                    hintText: 'e.g. Medical assistance needed at Block B',
                    controller: titleCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Details & Access Instructions',
                    hintText: 'Gate info, hazards, or responder notes',
                    maxLines: 3,
                    controller: descCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  if (canBroadcastAll)
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      children: AlertSeverity.values.map((s) {
                        return CalloraFilterChip(
                          label: s.label,
                          selected: severity == s,
                          onSelected: () => setModalState(() => severity = s),
                        );
                      }).toList(),
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Attach exact GPS beacon'),
                    subtitle: const Text(
                      'Visible only to verified Coordinators & Responders',
                    ),
                    value: shareExactBeacon,
                    onChanged: (v) =>
                        setModalState(() => shareExactBeacon = v),
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraButton(
                    label: severity == AlertSeverity.critical
                        ? 'Broadcast Critical Alert'
                        : 'Publish Alert',
                    icon: CalloraIcons.alerts,
                    variant: severity == AlertSeverity.critical
                        ? CalloraButtonVariant.emergency
                        : CalloraButtonVariant.primary,
                    expanded: true,
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty ||
                          descCtrl.text.trim().isEmpty) {
                        return;
                      }
                      widget.controller.broadcastAlert(
                        title: titleCtrl.text,
                        description: descCtrl.text,
                        severity: severity,
                        includeExactBeacon: shareExactBeacon,
                      );
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final location = widget.controller.locationShare;
    final canResolve =
        widget.controller.hasPermission(RolePermission.resolveAlerts);
    final canViewBeacons =
        widget.controller.hasPermission(RolePermission.viewExactLocationBeacons);

    final filteredAlerts = widget.controller.alerts.where((a) {
      if (_severityFilter == null) return true;
      return a.severity == _severityFilter;
    }).toList();

    return ListView(
      padding: CalloraSpacing.screenPadding,
      children: [
        CalloraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CalloraIconBadge(
                    icon: location.isActive
                        ? CalloraIcons.locationOn
                        : CalloraIcons.locationOff,
                    backgroundColor: location.isActive
                        ? colors.successContainer
                        : colors.surfaceMuted,
                    foregroundColor: location.isActive
                        ? colors.onSuccessContainer
                        : colors.textSecondary,
                  ),
                  const SizedBox(width: CalloraSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Live Location Sharing',
                          style: context.textTheme.titleMedium,
                        ),
                        Text(
                          location.isActive
                              ? '${location.precision.label} • ${location.expiresInLabel}'
                              : 'Paused — manual toggle or SOS required',
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: location.isActive,
                    onChanged: (_) =>
                        widget.controller.toggleLocationSharing(),
                  ),
                ],
              ),
              const SizedBox(height: CalloraSpacing.sm),
              Wrap(
                spacing: CalloraSpacing.xs,
                children: LocationPrecision.values.map((precision) {
                  return CalloraFilterChip(
                    label: precision.label,
                    selected: location.precision == precision,
                    onSelected: () =>
                        widget.controller.setLocationPrecision(precision),
                  );
                }).toList(),
              ),
              const SizedBox(height: CalloraSpacing.xs),
              Text(
                location.precision.privacyHint,
                style: context.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        CalloraButton(
          label: widget.controller
                  .hasPermission(RolePermission.broadcastCriticalAlert)
              ? 'Broadcast New Alert'
              : 'Send Personal SOS',
          icon: CalloraIcons.sos,
          variant: CalloraButtonVariant.emergency,
          expanded: true,
          onPressed: () => _openBroadcastSheet(context),
        ),
        const SizedBox(height: CalloraSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              CalloraFilterChip(
                label: 'All Alerts',
                selected: _severityFilter == null,
                onSelected: () => setState(() => _severityFilter = null),
              ),
              const SizedBox(width: CalloraSpacing.xs),
              ...AlertSeverity.values.map(
                (severity) => Padding(
                  padding: const EdgeInsets.only(right: CalloraSpacing.xs),
                  child: CalloraFilterChip(
                    label: severity.label,
                    icon: CalloraIcons.forAlertSeverity(severity),
                    selected: _severityFilter == severity,
                    onSelected: () =>
                        setState(() => _severityFilter = severity),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        ...filteredAlerts.map((alert) {
          final accent = switch (alert.severity) {
            AlertSeverity.critical => colors.emergency,
            AlertSeverity.urgent => colors.warning,
            AlertSeverity.advisory => colors.info,
          };

          return Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
            child: CalloraCard(
              accentColor: accent,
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
                  const SizedBox(height: 4),
                  Text(alert.description, style: context.textTheme.bodyMedium),
                  const SizedBox(height: CalloraSpacing.sm),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: [
                      CalloraToneChip(
                        label: alert.zoneLabel,
                        icon: CalloraIcons.locationZone,
                        tone: CalloraTone.info,
                      ),
                      if (alert.includesExactBeacon)
                        CalloraToneChip(
                          label: canViewBeacons
                              ? 'Exact Beacon Unlocked'
                              : 'Beacon Coordinator-Only',
                          icon: canViewBeacons
                              ? CalloraIcons.locationOn
                              : Icons.lock_outline_rounded,
                          tone: canViewBeacons
                              ? CalloraTone.success
                              : CalloraTone.warning,
                        ),
                      CalloraToneChip(
                        label: '${alert.responderCount} responders',
                        tone: CalloraTone.primary,
                      ),
                    ],
                  ),
                  if (canResolve && alert.status != AlertStatus.resolved) ...[
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: alert.status == AlertStatus.active
                          ? 'Acknowledge Alert'
                          : 'Mark Resolved',
                      icon: CalloraIcons.checkCircle,
                      variant: CalloraButtonVariant.tonal,
                      expanded: true,
                      onPressed: () =>
                          widget.controller.advanceAlertStatus(alert.id),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
