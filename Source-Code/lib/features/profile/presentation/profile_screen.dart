import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../core/theme/callora_typography.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/models/member_profile.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Member profile screen displaying unit details, availability, role-based
/// access permissions, and location emergency override controls.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = context.calloraColors;
        final user = controller.currentUser;
        final location = controller.locationShare;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Member Profile'),
            actions: [
              IconButton(
                tooltip: 'Open Settings',
                icon: const Icon(CalloraIcons.settings),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.settings),
              ),
            ],
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              CalloraCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: Text(
                        user.initials,
                        style: context.textTheme.titleLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: CalloraSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user.fullName,
                                  style: context.textTheme.titleLarge,
                                ),
                              ),
                              if (user.isVerified) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  CalloraIcons.verified,
                                  size: 18,
                                  color: colors.primary,
                                ),
                              ],
                            ],
                          ),
                          Text(
                            user.unitLabel,
                            style: context.textTheme.bodyMedium,
                          ),
                          Text(
                            user.phone,
                            style: CalloraTypography.tabularNumeric(
                              context.textTheme.bodySmall,
                            ),
                          ),
                        ],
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
                      'Household & Access Note',
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.medicalOrAccessNote,
                      style: context.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.md),
                    Text(
                      'Availability Status',
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      runSpacing: CalloraSpacing.xs,
                      children: AvailabilityStatus.values.map((status) {
                        return CalloraFilterChip(
                          label: status.label,
                          selected: user.availability == status,
                          onSelected: () =>
                              controller.updateAvailability(status),
                        );
                      }).toList(),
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
                        Expanded(
                          child: Text(
                            'Role-Based Access (RBAC)',
                            style: context.textTheme.titleMedium,
                          ),
                        ),
                        CalloraRoleBadge(role: user.role),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user.role.description,
                      style: context.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    Text(
                      'Preview Role Capabilities',
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      runSpacing: CalloraSpacing.xs,
                      children: UserRole.values.map((role) {
                        return CalloraFilterChip(
                          label: role.shortLabel,
                          icon: CalloraIcons.forRole(role),
                          selected: user.role == role,
                          onSelected: () => controller.switchRole(role),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: CalloraSpacing.md),
                    ...RolePermission.values.map((permission) {
                      final allowed = controller.hasPermission(permission);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              allowed
                                  ? Icons.check_circle_rounded
                                  : Icons.remove_circle_outline_rounded,
                              size: 18,
                              color:
                                  allowed ? colors.success : colors.textMuted,
                            ),
                            const SizedBox(width: CalloraSpacing.xs),
                            Expanded(
                              child: Text(
                                permission.label,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: allowed
                                      ? colors.textPrimary
                                      : colors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('SOS Emergency Location Override'),
                  subtitle: const Text(
                    'Automatically upgrade to Exact Beacon when you send a Critical SOS',
                  ),
                  value: location.emergencyOverrideEnabled,
                  onChanged: (_) => controller.toggleEmergencyOverride(),
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraButton(
                label: 'Theme & Accessibility Settings',
                icon: CalloraIcons.settings,
                variant: CalloraButtonVariant.outlined,
                expanded: true,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.settings),
              ),
            ],
          ),
        );
      },
    );
  }
}
