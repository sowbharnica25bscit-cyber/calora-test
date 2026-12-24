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

/// Phase 9: Editable member profile with photograph/avatar selection, contact
/// info, neighborhood address, emergency relationship, medical notes, role
/// capabilities, and privacy settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _relationshipController;
  late final TextEditingController _medicalController;
  late final TextEditingController _photoUrlController;

  late ProfilePhotoPreset _selectedPreset;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final user = widget.controller.currentUser;
    _nameController = TextEditingController(text: user.fullName);
    _phoneController = TextEditingController(text: user.phone);
    _addressController =
        TextEditingController(text: user.addressOrNeighborhood);
    _relationshipController =
        TextEditingController(text: user.emergencyRelationship);
    _medicalController = TextEditingController(text: user.medicalNotes);
    _photoUrlController = TextEditingController(text: user.photoUrl);
    _selectedPreset = user.photoPreset;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _relationshipController.dispose();
    _medicalController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _syncControllersFromUser(MemberProfile user) {
    _nameController.text = user.fullName;
    _phoneController.text = user.phone;
    _addressController.text = user.addressOrNeighborhood;
    _relationshipController.text = user.emergencyRelationship;
    _medicalController.text = user.medicalNotes;
    _photoUrlController.text = user.photoUrl;
    _selectedPreset = user.photoPreset;
  }

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.controller.updateCurrentUserProfile(
      fullName: _nameController.text,
      phone: _phoneController.text,
      addressOrNeighborhood: _addressController.text,
      emergencyRelationship: _relationshipController.text,
      medicalNotes: _medicalController.text,
      photoUrl: _photoUrlController.text,
      photoPreset: _selectedPreset,
    );
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Member profile updated.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final colors = context.calloraColors;
        final user = widget.controller.currentUser;
        final location = widget.controller.locationShare;
        final privacy = user.privacy;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Member Profile'),
            actions: [
              TextButton.icon(
                onPressed: () {
                  if (_isEditing) {
                    _syncControllersFromUser(user);
                    setState(() => _isEditing = false);
                  } else {
                    _syncControllersFromUser(user);
                    setState(() => _isEditing = true);
                  }
                },
                icon: Icon(
                  _isEditing ? Icons.close_rounded : Icons.edit_outlined,
                ),
                label: Text(_isEditing ? 'Cancel' : 'Edit'),
              ),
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
                    CalloraMemberAvatar(
                      member: user,
                      radius: 32,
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
                            user.addressOrNeighborhood,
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
              if (_isEditing)
                _buildEditForm(context)
              else
                _buildProfileDetailsCard(context, user),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                              widget.controller.updateAvailability(status),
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
                    Text(
                      'Privacy Settings',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Control what verified neighbors and responders can view on your profile.',
                      style: context.textTheme.bodySmall,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Share phone number with neighbors'),
                      subtitle: const Text(
                        'When off, only Coordinators and Responders see your number',
                      ),
                      value: privacy.sharePhoneWithNeighbors,
                      onChanged: (v) => widget.controller.updatePrivacySettings(
                        privacy.copyWith(sharePhoneWithNeighbors: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title:
                          const Text('Share exact address with neighbors'),
                      subtitle: const Text(
                        'When off, neighbors see sector level only',
                      ),
                      value: privacy.shareAddressWithNeighbors,
                      onChanged: (v) => widget.controller.updatePrivacySettings(
                        privacy.copyWith(shareAddressWithNeighbors: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Restrict medical notes to responders'),
                      subtitle: const Text(
                        'Limits health & mobility notes to Responders and Admins',
                      ),
                      value: privacy.medicalNotesRespondersOnly,
                      onChanged: (v) => widget.controller.updatePrivacySettings(
                        privacy.copyWith(medicalNotesRespondersOnly: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Share live neighborhood location'),
                      subtitle: const Text(
                        'Syncs with your active zone or beacon sharing state',
                      ),
                      value: privacy.shareLiveLocation,
                      onChanged: (v) => widget.controller.updatePrivacySettings(
                        privacy.copyWith(shareLiveLocation: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('SOS Emergency Location Override'),
                      subtitle: const Text(
                        'Automatically upgrade to Exact Beacon when you send a Critical SOS',
                      ),
                      value: location.emergencyOverrideEnabled,
                      onChanged: (_) =>
                          widget.controller.toggleEmergencyOverride(),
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
                          onSelected: () => widget.controller.switchRole(role),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: CalloraSpacing.md),
                    ...RolePermission.values.map((permission) {
                      final allowed =
                          widget.controller.hasPermission(permission);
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

  Widget _buildProfileDetailsCard(BuildContext context, MemberProfile user) {
    return CalloraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Emergency & Household Details',
                  style: context.textTheme.titleMedium,
                ),
              ),
              CalloraButton(
                label: 'Edit Profile',
                icon: Icons.edit_outlined,
                variant: CalloraButtonVariant.tonal,
                onPressed: () {
                  _syncControllersFromUser(user);
                  setState(() => _isEditing = true);
                },
              ),
            ],
          ),
          const SizedBox(height: CalloraSpacing.sm),
          _ProfileDetailRow(
            icon: CalloraIcons.phone,
            label: 'Phone Number',
            value: user.phone,
          ),
          const SizedBox(height: CalloraSpacing.xs),
          _ProfileDetailRow(
            icon: CalloraIcons.locationZone,
            label: 'Address / Neighborhood',
            value: user.addressOrNeighborhood,
          ),
          const SizedBox(height: CalloraSpacing.xs),
          _ProfileDetailRow(
            icon: Icons.family_restroom_outlined,
            label: 'Emergency Relationship',
            value: user.emergencyRelationship,
          ),
          const SizedBox(height: CalloraSpacing.xs),
          _ProfileDetailRow(
            icon: Icons.medical_information_outlined,
            label: 'Medical & Access Notes',
            value: user.medicalNotes,
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(BuildContext context) {
    return CalloraCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Edit Member Profile',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: CalloraSpacing.sm),
            Text(
              'Profile Photograph Style',
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: CalloraSpacing.xs),
            Wrap(
              spacing: CalloraSpacing.xs,
              runSpacing: CalloraSpacing.xs,
              children: ProfilePhotoPreset.values.map((preset) {
                return CalloraFilterChip(
                  label: preset.label,
                  icon: preset.icon,
                  selected: _selectedPreset == preset,
                  onSelected: () => setState(() => _selectedPreset = preset),
                );
              }).toList(),
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Photo URL (optional)',
              hintText: 'https://... or leave blank to use badge photo',
              prefixIcon: Icons.photo_camera_outlined,
              controller: _photoUrlController,
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Full Name',
              prefixIcon: CalloraIcons.profile,
              controller: _nameController,
              validator: (v) {
                if (v == null || v.trim().length < 2) {
                  return 'Enter at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Phone Number',
              prefixIcon: CalloraIcons.phone,
              keyboardType: TextInputType.phone,
              controller: _phoneController,
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length < 10) {
                  return 'Enter a valid 10+ digit phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Address or Neighborhood',
              prefixIcon: CalloraIcons.locationZone,
              controller: _addressController,
              validator: (v) {
                if (v == null || v.trim().length < 3) {
                  return 'Enter your address or neighborhood sector';
                }
                return null;
              },
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Emergency Relationship',
              hintText: 'e.g. Spouse — Meera Menon (+1 555-288-1045)',
              prefixIcon: Icons.family_restroom_outlined,
              controller: _relationshipController,
              validator: (v) {
                if (v == null || v.trim().length < 3) {
                  return 'Specify an emergency relationship contact';
                }
                return null;
              },
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Medical Notes',
              hintText: 'Allergies, prescriptions, mobility or gate notes',
              prefixIcon: Icons.medical_information_outlined,
              maxLines: 3,
              controller: _medicalController,
            ),
            const SizedBox(height: CalloraSpacing.md),
            CalloraButton(
              label: 'Save Profile',
              icon: CalloraIcons.checkCircle,
              expanded: true,
              onPressed: _saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: CalloraSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.textTheme.bodySmall),
              Text(value, style: context.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
