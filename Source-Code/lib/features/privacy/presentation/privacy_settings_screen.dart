import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/models/member_profile.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Dedicated Privacy & Permissions screen controlling phone, address, location,
/// medical details, notification permissions, and family/community visibility.
class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final privacy = controller.currentUser.privacy;
        final strings = controller.strings;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.privacyTitle),
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              const CalloraStatusBanner(
                title: 'Privacy-first defaults enabled',
                subtitle:
                    'You decide who can view phone numbers, home addresses, live location, and medical details.',
                icon: Icons.shield_outlined,
                tone: CalloraTone.primary,
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Audience Visibility',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Family Group Visibility'),
                      subtitle: const Text(
                        'Allow linked family ICE members to view your safety status',
                      ),
                      value: privacy.familyVisibilityEnabled,
                      onChanged: (v) => controller.updatePrivacySettings(
                        privacy.copyWith(familyVisibilityEnabled: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Community Directory Visibility'),
                      subtitle: const Text(
                        'Appear in your neighborhood block directory for check-ins',
                      ),
                      value: privacy.communityVisibilityEnabled,
                      onChanged: (v) => controller.updatePrivacySettings(
                        privacy.copyWith(communityVisibilityEnabled: v),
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
                      'Field-Level Controls',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    _ScopePicker(
                      icon: CalloraIcons.phone,
                      label: 'Phone Number',
                      selected: privacy.phoneVisibility,
                      onChanged: (scope) => controller.updatePrivacySettings(
                        privacy.copyWith(
                          phoneVisibility: scope,
                          sharePhoneWithNeighbors:
                              scope == VisibilityScope.community,
                        ),
                      ),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    _ScopePicker(
                      icon: Icons.home_outlined,
                      label: 'Home Address',
                      selected: privacy.addressVisibility,
                      onChanged: (scope) => controller.updatePrivacySettings(
                        privacy.copyWith(
                          addressVisibility: scope,
                          shareAddressWithNeighbors:
                              scope == VisibilityScope.community,
                        ),
                      ),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    _ScopePicker(
                      icon: CalloraIcons.locationOn,
                      label: 'Live Location',
                      selected: privacy.locationVisibility,
                      onChanged: (scope) => controller.updatePrivacySettings(
                        privacy.copyWith(
                          locationVisibility: scope,
                          shareLiveLocation:
                              scope != VisibilityScope.privateOnly,
                        ),
                      ),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    _ScopePicker(
                      icon: Icons.medical_information_outlined,
                      label: 'Medical Details',
                      selected: privacy.medicalVisibility,
                      onChanged: (scope) => controller.updatePrivacySettings(
                        privacy.copyWith(
                          medicalVisibility: scope,
                          medicalNotesRespondersOnly:
                              scope != VisibilityScope.community,
                        ),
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
                      'Notification Permissions',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Emergency Alert Notifications'),
                      value: privacy.allowEmergencyNotifications,
                      onChanged: (v) => controller.updatePrivacySettings(
                        privacy.copyWith(allowEmergencyNotifications: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Group Message Notifications'),
                      value: privacy.allowGroupNotifications,
                      onChanged: (v) => controller.updatePrivacySettings(
                        privacy.copyWith(allowGroupNotifications: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Announcement Notifications'),
                      value: privacy.allowAnnouncementNotifications,
                      onChanged: (v) => controller.updatePrivacySettings(
                        privacy.copyWith(allowAnnouncementNotifications: v),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScopePicker extends StatelessWidget {
  const _ScopePicker({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final VisibilityScope selected;
  final ValueChanged<VisibilityScope> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: context.calloraColors.primary),
            const SizedBox(width: CalloraSpacing.xs),
            Text(label, style: context.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: CalloraSpacing.xxs),
        Wrap(
          spacing: CalloraSpacing.xs,
          runSpacing: CalloraSpacing.xxs,
          children: VisibilityScope.values.map((scope) {
            return CalloraFilterChip(
              label: scope.label,
              selected: selected == scope,
              onSelected: () => onChanged(scope),
            );
          }).toList(),
        ),
      ],
    );
  }
}
