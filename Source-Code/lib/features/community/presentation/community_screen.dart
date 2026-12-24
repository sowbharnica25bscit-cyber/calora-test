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

/// Phase 13: Community management, announcements (text, images, categories,
/// scheduling, pinning, author info, read status), and member directory.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  _CommunitySection _section = _CommunitySection.announcements;
  UserRole? _roleFilter;
  AnnouncementCategory? _categoryFilter;

  void _openAnnouncementSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final imageUrlCtrl = TextEditingController();
    final imageCaptionCtrl = TextEditingController();
    final scheduleCtrl = TextEditingController();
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
                  CalloraTextField(
                    label: 'Image URL (optional)',
                    hintText: 'https://... photo or map diagram',
                    prefixIcon: Icons.image_outlined,
                    controller: imageUrlCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Image Caption (optional)',
                    hintText: 'e.g. Assembly Point Map',
                    controller: imageCaptionCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Schedule Publish Time (optional)',
                    hintText: 'e.g. Tomorrow, 08:00 AM',
                    prefixIcon: Icons.schedule_rounded,
                    controller: scheduleCtrl,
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
                        imageUrl: imageUrlCtrl.text,
                        imageCaption: imageCaptionCtrl.text,
                        scheduledForLabel: scheduleCtrl.text,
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
    final unreadCount = widget.controller.unreadAnnouncementCount;

    final announcements = widget.controller.announcements.where((a) {
      if (_categoryFilter == null) return true;
      return a.category == _categoryFilter;
    }).toList()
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
          Row(
            children: [
              CalloraToneChip(
                label: unreadCount > 0
                    ? '$unreadCount unread notices'
                    : 'All notices read',
                icon: unreadCount > 0
                    ? Icons.mark_email_unread_outlined
                    : Icons.done_all_rounded,
                tone: unreadCount > 0 ? CalloraTone.warning : CalloraTone.success,
              ),
              const Spacer(),
              if (unreadCount > 0)
                TextButton(
                  onPressed: widget.controller.markAllAnnouncementsRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          const SizedBox(height: CalloraSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                CalloraFilterChip(
                  label: 'All',
                  selected: _categoryFilter == null,
                  onSelected: () => setState(() => _categoryFilter = null),
                ),
                const SizedBox(width: CalloraSpacing.xs),
                ...AnnouncementCategory.values.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: CalloraSpacing.xs),
                    child: CalloraFilterChip(
                      label: c.label,
                      icon: CalloraIcons.forAnnouncementCategory(c),
                      selected: _categoryFilter == c,
                      onSelected: () => setState(() => _categoryFilter = c),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CalloraSpacing.sm),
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
                accentColor: item.isPinned
                    ? colors.primary
                    : (!item.isRead ? colors.secondary : null),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      runSpacing: CalloraSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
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
                        if (item.isPinned)
                          const CalloraToneChip(
                            label: 'Pinned',
                            icon: CalloraIcons.pin,
                            tone: CalloraTone.info,
                          ),
                        if (item.isScheduled)
                          CalloraToneChip(
                            label: 'Scheduled: ${item.scheduledForLabel}',
                            icon: Icons.schedule_rounded,
                            tone: CalloraTone.warning,
                          ),
                        CalloraToneChip(
                          label: item.isRead ? 'Read' : 'Unread',
                          icon: item.isRead
                              ? Icons.done_all_rounded
                              : Icons.circle,
                          tone: item.isRead
                              ? CalloraTone.success
                              : CalloraTone.emergency,
                        ),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Text(item.title, style: context.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(item.body, style: context.textTheme.bodyMedium),
                    if (item.hasMedia) ...[
                      const SizedBox(height: CalloraSpacing.sm),
                      _AnnouncementMediaCard(item: item),
                    ],
                    const SizedBox(height: CalloraSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.authorName} • ${item.publishedLabel}',
                            style: context.textTheme.bodySmall,
                          ),
                        ),
                        CalloraRoleBadge(role: item.authorRole),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => widget.controller
                              .toggleAnnouncementRead(item.id),
                          icon: Icon(
                            item.isRead
                                ? Icons.mark_email_unread_outlined
                                : Icons.done_rounded,
                            size: 18,
                          ),
                          label: Text(
                            item.isRead ? 'Mark unread' : 'Mark read',
                          ),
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

class _AnnouncementMediaCard extends StatelessWidget {
  const _AnnouncementMediaCard({required this.item});

  final Announcement item;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final hasNetworkUrl = item.imageUrl.trim().startsWith('http');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: CalloraRadii.button,
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasNetworkUrl)
            Image.network(
              item.imageUrl.trim(),
              height: 140,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _MediaPlaceholder(colors: colors),
            )
          else
            _MediaPlaceholder(colors: colors),
          if (item.imageCaption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CalloraSpacing.sm,
                vertical: CalloraSpacing.xs,
              ),
              child: Text(
                item.imageCaption,
                style: context.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder({required this.colors});

  final dynamic colors;

  @override
  Widget build(BuildContext context) {
    final c = context.calloraColors;
    return Container(
      height: 84,
      color: c.primaryContainer.withValues(alpha: 0.45),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, color: c.onPrimaryContainer),
          const SizedBox(width: CalloraSpacing.xs),
          Text(
            'Attached Media Preview',
            style: context.textTheme.labelMedium?.copyWith(
              color: c.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
