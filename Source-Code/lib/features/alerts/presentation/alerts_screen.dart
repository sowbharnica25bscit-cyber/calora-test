import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/models/alert_item.dart';
import '../../../domain/models/location_share.dart';
import '../../../domain/models/member_profile.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Phase 14: Emergency alerts workflow for sending urgent notifications with
/// severity, location, instructions, affected member, and confirmation status.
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
    final locationCtrl = TextEditingController(
      text: widget.controller.locationShare.zoneLabel,
    );
    final instructionsCtrl = TextEditingController(
      text: 'Move clear of the area and tap Confirm Safe once checked in.',
    );
    final affectedCtrl = TextEditingController(text: 'All Sector Residents');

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
            return SingleChildScrollView(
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
                        ? 'Send Emergency Alert'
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
                    label: 'Details',
                    hintText: 'Describe the situation briefly',
                    maxLines: 2,
                    controller: descCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Location / Zone',
                    hintText: 'e.g. Maple Court • Gate B',
                    prefixIcon: CalloraIcons.locationZone,
                    controller: locationCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Action Instructions',
                    hintText: 'Clear next steps for residents & responders',
                    maxLines: 2,
                    controller: instructionsCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Affected Member or Group',
                    hintText: 'e.g. Priya Nair (Unit 2C) or Block A',
                    prefixIcon: CalloraIcons.profile,
                    controller: affectedCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  if (canBroadcastAll) ...[
                    Text('Severity', style: context.textTheme.titleSmall),
                    const SizedBox(height: CalloraSpacing.xxs),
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
                  ],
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
                        zoneLabel: locationCtrl.text,
                        instructions: instructionsCtrl.text,
                        affectedMemberName: affectedCtrl.text,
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
    final currentUserName = widget.controller.currentUser.fullName;

    final filteredAlerts = widget.controller.alerts.where((a) {
      if (_severityFilter == null) return true;
      return a.severity == _severityFilter;
    }).toList();

    final safeCount = widget.controller.members
        .where((m) => m.safetyStatus == SafetyCheckStatus.safe)
        .length;
    final assistCount = widget.controller.members
        .where((m) => m.safetyStatus == SafetyCheckStatus.needAssistance)
        .length;
    final unavailCount = widget.controller.members
        .where((m) => m.safetyStatus == SafetyCheckStatus.unavailable)
        .length;
    final userSafety = widget.controller.currentUser.safetyStatus;

    return ListView(
      padding: CalloraSpacing.screenPadding,
      children: [
        CalloraCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Live Safety Check-In',
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    widget.controller.currentUser.lastSafetyCheckLabel,
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: CalloraSpacing.xs),
              Wrap(
                spacing: CalloraSpacing.xs,
                runSpacing: CalloraSpacing.xs,
                children: SafetyCheckStatus.values.map((status) {
                  return CalloraFilterChip(
                    label: status.label,
                    selected: userSafety == status,
                    onSelected: () =>
                        widget.controller.updateSafetyStatus(status),
                  );
                }).toList(),
              ),
              const SizedBox(height: CalloraSpacing.xs),
              Wrap(
                spacing: CalloraSpacing.xs,
                runSpacing: CalloraSpacing.xxs,
                children: [
                  CalloraToneChip(
                    label: '$safeCount Safe',
                    tone: CalloraTone.success,
                  ),
                  CalloraToneChip(
                    label: '$assistCount Need Assistance',
                    tone: assistCount > 0
                        ? CalloraTone.emergency
                        : CalloraTone.info,
                  ),
                  CalloraToneChip(
                    label: '$unavailCount Unavailable',
                    tone: CalloraTone.warning,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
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
          final userConfirmed = alert.isConfirmedBy(currentUserName);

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
                  CalloraStatusBanner(
                    title: 'Instructions',
                    subtitle: alert.instructions,
                    icon: Icons.assignment_outlined,
                    tone: alert.severity == AlertSeverity.critical
                        ? CalloraTone.emergency
                        : CalloraTone.warning,
                  ),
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
                      CalloraToneChip(
                        label: 'Affected: ${alert.affectedMemberName}',
                        icon: CalloraIcons.profile,
                        tone: CalloraTone.warning,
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
                        label:
                            'Confirmed (${alert.confirmedByNames.length})',
                        icon: CalloraIcons.checkCircle,
                        tone: CalloraTone.success,
                      ),
                    ],
                  ),
                  if (alert.confirmedByNames.isNotEmpty) ...[
                    const SizedBox(height: CalloraSpacing.xs),
                    Text(
                      'Confirmed by: ${alert.confirmedByNames.join(', ')}',
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: CalloraSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: CalloraButton(
                          label: userConfirmed
                              ? 'Confirmed'
                              : 'Confirm Receipt / Safe',
                          icon: CalloraIcons.checkCircle,
                          variant: userConfirmed
                              ? CalloraButtonVariant.outlined
                              : CalloraButtonVariant.primary,
                          onPressed: userConfirmed
                              ? null
                              : () => widget.controller
                                  .confirmAlertReceipt(alert.id),
                        ),
                      ),
                      if (canResolve &&
                          alert.status != AlertStatus.resolved) ...[
                        const SizedBox(width: CalloraSpacing.xs),
                        Expanded(
                          child: CalloraButton(
                            label: alert.status == AlertStatus.active
                                ? 'Acknowledge'
                                : 'Resolve',
                            icon: Icons.task_alt_rounded,
                            variant: CalloraButtonVariant.tonal,
                            onPressed: () =>
                                widget.controller.advanceAlertStatus(alert.id),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
