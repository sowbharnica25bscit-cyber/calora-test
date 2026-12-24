import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/models/announcement.dart';
import '../../../domain/models/member_profile.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

enum _CommunitySection { announcements, members }

/// Community management, announcements feed, and verified member directory.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  _CommunitySection _section = _CommunitySection.announcements;
  UserRole? _roleFilter;

  void _openAnnouncementSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    var category = AnnouncementCategory.safety;
    var pin = false;
    final canPin =
        widget.controller.hasPermission(RolePermission.pinAnnouncement);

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
                    'New Community Announcement',
                    style: context.textTheme.titleLarge,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Headline',
                    hintText: 'e.g. Gate B keypad reset completed',
                    controller: titleCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Message',
                    hintText: 'Share details residents should know...',
                    maxLines: 3,
                    controller: bodyCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    children: AnnouncementCategory.values.map((c) {
                      return CalloraFilterChip(
                        label: c.label,
                        selected: category == c,
                        onSelected: () => setModalState(() => category = c),
                      );
                    }).toList(),
                  ),
                  if (canPin)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin to top of community feed'),
                      value: pin,
                      onChanged: (v) => setModalState(() => pin = v),
                    ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraButton(
                    label: 'Publish Announcement',
                    icon: CalloraIcons.announcement,
                    expanded: true,
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty ||
                          bodyCtrl.text.trim().isEmpty) {
                        return;
                      }
                      widget.controller.createAnnouncement(
                        title: titleCtrl.text,
                        body: bodyCtrl.text,
                        category: category,
                        pin: pin,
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
    final community = widget.controller.activeCommunity;
    final canPost =
        widget.controller.hasPermission(RolePermission.createAnnouncement);
    final canPin =
        widget.controller.hasPermission(RolePermission.pinAnnouncement);

    final announcements = [...widget.controller.announcements]
      ..sort((a, b) => (b.isPinned ? 1 : 0) - (a.isPinned ? 1 : 0));

    final members = widget.controller.members.where((m) {
      if (_roleFilter == null) return true;
      return m.role == _roleFilter;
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
                  Expanded(
                    child: Text(
                      community.name,
                      style: context.textTheme.headlineSmall,
                    ),
                  ),
                  if (community.isVerified)
                    const CalloraToneChip(
                      label: 'Verified Hub',
                      icon: CalloraIcons.verified,
                      tone: CalloraTone.success,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                community.description,
                style: context.textTheme.bodyMedium,
              ),
              const SizedBox(height: CalloraSpacing.sm),
              Wrap(
                spacing: CalloraSpacing.xs,
                runSpacing: CalloraSpacing.xs,
                children: [
                  CalloraToneChip(
                    label: community.zoneLabel,
                    icon: CalloraIcons.locationZone,
                    tone: CalloraTone.info,
                  ),
                  CalloraToneChip(
                    label: 'Invite: ${community.inviteCode}',
                    tone: CalloraTone.primary,
                  ),
                ],
              ),
              const SizedBox(height: CalloraSpacing.sm),
              CalloraButton(
                label: 'Switch or Create Community',
                icon: Icons.swap_horiz_rounded,
                variant: CalloraButtonVariant.outlined,
                expanded: true,
                onPressed: () => Navigator.of(context)
                    .pushNamed(AppRoutes.communityOnboarding),
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        SegmentedButton<_CommunitySection>(
          segments: const [
            ButtonSegment(
              value: _CommunitySection.announcements,
              icon: Icon(CalloraIcons.announcement),
              label: Text('Announcements'),
            ),
            ButtonSegment(
              value: _CommunitySection.members,
              icon: Icon(CalloraIcons.community),
              label: Text('Members'),
            ),
          ],
          selected: {_section},
          onSelectionChanged: (selection) =>
              setState(() => _section = selection.first),
        ),
        const SizedBox(height: CalloraSpacing.md),
        if (_section == _CommunitySection.announcements) ...[
          if (canPost)
            CalloraButton(
              label: 'Post Community Announcement',
              icon: CalloraIcons.add,
              expanded: true,
              onPressed: () => _openAnnouncementSheet(context),
            )
          else
            const CalloraStatusBanner(
              title: 'Resident Read-Only Feed',
              subtitle:
                  'Block Coordinators, Admins, and Responders can publish official community announcements.',
              icon: Icons.lock_outline_rounded,
              tone: CalloraTone.info,
            ),
          const SizedBox(height: CalloraSpacing.md),
          ...announcements.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
              child: CalloraCard(
                accentColor: item.isPinned ? colors.primary : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CalloraToneChip(
                          label: item.category.label,
                          icon: CalloraIcons.forAnnouncementCategory(
                            item.category,
                          ),
                          tone: item.category == AnnouncementCategory.safety
                              ? CalloraTone.primary
                              : CalloraTone.warning,
                        ),
                        const SizedBox(width: CalloraSpacing.xs),
                        if (item.isPinned)
                          const CalloraToneChip(
                            label: 'Pinned',
                            icon: CalloraIcons.pin,
                            tone: CalloraTone.info,
                          ),
                        const Spacer(),
                        if (canPin)
                          IconButton(
                            tooltip: item.isPinned ? 'Unpin' : 'Pin notice',
                            icon: Icon(
                              item.isPinned
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                            ),
                            onPressed: () => widget.controller
                                .togglePinAnnouncement(item.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Text(item.title, style: context.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(item.body, style: context.textTheme.bodyMedium),
                    const SizedBox(height: CalloraSpacing.sm),
                    Row(
                      children: [
                        Text(
                          '${item.authorName} • ${item.publishedLabel}',
                          style: context.textTheme.bodySmall,
                        ),
                        const Spacer(),
                        CalloraRoleBadge(role: item.authorRole),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ] else ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                CalloraFilterChip(
                  label: 'All Roles',
                  selected: _roleFilter == null,
                  onSelected: () => setState(() => _roleFilter = null),
                ),
                const SizedBox(width: CalloraSpacing.xs),
                ...UserRole.values.map(
                  (role) => Padding(
                    padding: const EdgeInsets.only(right: CalloraSpacing.xs),
                    child: CalloraFilterChip(
                      label: role.shortLabel,
                      icon: CalloraIcons.forRole(role),
                      selected: _roleFilter == role,
                      onSelected: () => setState(() => _roleFilter = role),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CalloraSpacing.md),
          ...members.map(
            (member) => Padding(
              padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
              child: CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CalloraMemberAvatar(member: member, radius: 22),
                        const SizedBox(width: CalloraSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      member.fullName,
                                      style: context.textTheme.titleMedium,
                                    ),
                                  ),
                                  if (member.isVerified) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      CalloraIcons.verified,
                                      size: 16,
                                      color: colors.primary,
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                member.unitLabel,
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CalloraRoleBadge(role: member.role),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Text(
                      member.medicalOrAccessNote,
                      style: context.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      children: [
                        CalloraToneChip(
                          label: member.availability.label,
                          tone: member.availability ==
                                  AvailabilityStatus.available
                              ? CalloraTone.success
                              : CalloraTone.warning,
                        ),
                        CalloraToneChip(
                          label: member.locationShareEnabled
                              ? 'Location Active'
                              : 'Location Private',
                          icon: member.locationShareEnabled
                              ? CalloraIcons.locationOn
                              : CalloraIcons.locationOff,
                          tone: member.locationShareEnabled
                              ? CalloraTone.info
                              : CalloraTone.warning,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
