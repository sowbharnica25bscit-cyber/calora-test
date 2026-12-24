import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../core/theme/callora_typography.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/models/contact_group.dart';
import '../../../domain/models/emergency_contact.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

enum _ContactsTab { directory, groups }

/// Phase 11 & 12: Emergency contacts directory (categories, priority ordering,
/// phone/SMS actions, member assignments, offline access) and admin-managed
/// contact groups (neighbourhood, family, building, volunteer).
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _searchController = TextEditingController();
  _ContactsTab _activeTab = _ContactsTab.directory;
  ContactCategory? _selectedCategory;
  ContactGroupType? _selectedGroupType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _memberNameById(String id) {
    final matches = widget.controller.members.where((m) => m.id == id);
    return matches.isEmpty ? id : matches.first.fullName;
  }

  void _openAddContactSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final smsCtrl = TextEditingController(
      text: 'CALLORA ALERT: Requesting urgent assistance in our zone.',
    );
    var category = ContactCategory.family;
    var isPrimary = true;
    var offlineReady = true;
    final selectedMembers = <String>{widget.controller.currentUser.id};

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
                    'Add Emergency Contact',
                    style: context.textTheme.titleLarge,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Contact Name',
                    hintText: 'e.g. Dr. Kavita Rao',
                    controller: nameCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Role or Service',
                    hintText: 'e.g. On-call Physician',
                    controller: roleCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Phone Number',
                    hintText: '+1 (555) 000-1234',
                    keyboardType: TextInputType.phone,
                    controller: phoneCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Default SMS Message',
                    maxLines: 2,
                    controller: smsCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Text('Category', style: context.textTheme.titleSmall),
                  const SizedBox(height: CalloraSpacing.xxs),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: ContactCategory.values.map((c) {
                      return CalloraFilterChip(
                        label: c.label,
                        selected: category == c,
                        onSelected: () => setModalState(() => category = c),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Text('Assign Members', style: context.textTheme.titleSmall),
                  const SizedBox(height: CalloraSpacing.xxs),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: widget.controller.members.map((m) {
                      final isSelected = selectedMembers.contains(m.id);
                      return CalloraFilterChip(
                        label: m.fullName,
                        selected: isSelected,
                        onSelected: () => setModalState(() {
                          if (isSelected) {
                            selectedMembers.remove(m.id);
                          } else {
                            selectedMembers.add(m.id);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark as primary ICE contact'),
                    value: isPrimary,
                    onChanged: (v) => setModalState(() => isPrimary = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cache for offline access'),
                    value: offlineReady,
                    onChanged: (v) => setModalState(() => offlineReady = v),
                  ),
                  CalloraButton(
                    label: 'Save Emergency Contact',
                    icon: CalloraIcons.contacts,
                    expanded: true,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty ||
                          phoneCtrl.text.trim().isEmpty) {
                        return;
                      }
                      widget.controller.addEmergencyContact(
                        name: nameCtrl.text,
                        roleOrService: roleCtrl.text.trim().isEmpty
                            ? category.label
                            : roleCtrl.text,
                        phone: phoneCtrl.text,
                        category: category,
                        isPrimary: isPrimary,
                        assignedMemberIds: selectedMembers.toList(),
                        isAvailableOffline: offlineReady,
                        smsTemplate: smsCtrl.text,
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

  void _openCreateGroupSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var groupType = ContactGroupType.neighbourhood;
    final selectedMembers = <String>{widget.controller.currentUser.id};
    final selectedContacts = <String>{};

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
                    'Create Contact Group',
                    style: context.textTheme.titleLarge,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Group Name',
                    hintText: 'e.g. Oakridge Volunteer Response',
                    controller: nameCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Description',
                    hintText: 'Purpose and coordination protocol',
                    maxLines: 2,
                    controller: descCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Text('Group Type', style: context.textTheme.titleSmall),
                  const SizedBox(height: CalloraSpacing.xxs),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: ContactGroupType.values.map((t) {
                      return CalloraFilterChip(
                        label: t.label,
                        selected: groupType == t,
                        onSelected: () => setModalState(() => groupType = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Text('Include Members', style: context.textTheme.titleSmall),
                  const SizedBox(height: CalloraSpacing.xxs),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: widget.controller.members.map((m) {
                      final active = selectedMembers.contains(m.id);
                      return CalloraFilterChip(
                        label: m.fullName,
                        selected: active,
                        onSelected: () => setModalState(() {
                          if (active) {
                            selectedMembers.remove(m.id);
                          } else {
                            selectedMembers.add(m.id);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Text('Link Emergency Contacts',
                      style: context.textTheme.titleSmall),
                  const SizedBox(height: CalloraSpacing.xxs),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: widget.controller.contacts.map((c) {
                      final active = selectedContacts.contains(c.id);
                      return CalloraFilterChip(
                        label: c.name,
                        selected: active,
                        onSelected: () => setModalState(() {
                          if (active) {
                            selectedContacts.remove(c.id);
                          } else {
                            selectedContacts.add(c.id);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: CalloraSpacing.md),
                  CalloraButton(
                    label: 'Save Contact Group',
                    icon: CalloraIcons.community,
                    expanded: true,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      widget.controller.createContactGroup(
                        name: nameCtrl.text,
                        type: groupType,
                        description: descCtrl.text.trim().isEmpty
                            ? '${groupType.label} coordination group.'
                            : descCtrl.text,
                        memberIds: selectedMembers.toList(),
                        contactIds: selectedContacts.toList(),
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

  void _showContactActionDialog(
    BuildContext context,
    EmergencyContact contact,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final current = widget.controller.contacts.firstWhere(
              (c) => c.id == contact.id,
              orElse: () => contact,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.all(CalloraSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(current.name, style: context.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Priority #${current.priority} • ${current.roleOrService} • ${current.phone}',
                    style: CalloraTypography.tabularNumeric(
                      context.textTheme.bodyMedium,
                    ),
                  ),
                  if (current.notes.isNotEmpty) ...[
                    const SizedBox(height: CalloraSpacing.xs),
                    Text(current.notes, style: context.textTheme.bodySmall),
                  ],
                  const SizedBox(height: CalloraSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: CalloraButton(
                          label: 'Call Now',
                          icon: CalloraIcons.phone,
                          variant: current.category ==
                                      ContactCategory.fireRescue ||
                                  current.category == ContactCategory.medical
                              ? CalloraButtonVariant.emergency
                              : CalloraButtonVariant.primary,
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Dialing ${current.name} (${current.phone})...',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: CalloraSpacing.xs),
                      Expanded(
                        child: CalloraButton(
                          label: 'Send SMS',
                          icon: Icons.sms_outlined,
                          variant: CalloraButtonVariant.tonal,
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'SMS queued to ${current.phone}: "${current.smsTemplate}"',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Text(
                    'Assigned Members',
                    style: context.textTheme.titleSmall,
                  ),
                  const SizedBox(height: CalloraSpacing.xs),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: widget.controller.members.map((m) {
                      final assigned = current.assignedMemberIds.contains(m.id);
                      return CalloraFilterChip(
                        label: m.fullName,
                        selected: assigned,
                        onSelected: () => widget.controller
                            .toggleMemberAssignmentForContact(current.id, m.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available offline'),
                    subtitle: const Text(
                      'Cached on device when network signal is lost',
                    ),
                    value: current.isAvailableOffline,
                    onChanged: (_) => widget.controller
                        .toggleContactOfflineAvailability(current.id),
                  ),
                  CalloraButton(
                    label: current.isPrimary
                        ? 'Remove Primary Pin'
                        : 'Pin as Primary ICE',
                    variant: CalloraButtonVariant.outlined,
                    expanded: true,
                    onPressed: () {
                      widget.controller.togglePrimaryContact(current.id);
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
    final canManageGroups =
        widget.controller.hasPermission(RolePermission.manageMembers);

    return ListView(
      padding: CalloraSpacing.screenPadding,
      children: [
        SegmentedButton<_ContactsTab>(
          segments: const [
            ButtonSegment(
              value: _ContactsTab.directory,
              icon: Icon(CalloraIcons.contacts),
              label: Text('Directory'),
            ),
            ButtonSegment(
              value: _ContactsTab.groups,
              icon: Icon(CalloraIcons.community),
              label: Text('Contact Groups'),
            ),
          ],
          selected: {_activeTab},
          onSelectionChanged: (sel) => setState(() => _activeTab = sel.first),
        ),
        const SizedBox(height: CalloraSpacing.md),
        if (_activeTab == _ContactsTab.directory)
          ..._buildDirectory(context)
        else
          ..._buildGroups(context, canManageGroups),
      ],
    );
  }

  List<Widget> _buildDirectory(BuildContext context) {
    final colors = context.calloraColors;
    final query = _searchController.text.trim().toLowerCase();

    final filtered = widget.controller.contacts.where((contact) {
      if (_selectedCategory != null && contact.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return contact.name.toLowerCase().contains(query) ||
          contact.roleOrService.toLowerCase().contains(query) ||
          contact.phone.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));

    return [
      CalloraStatusBanner(
        title:
            '${widget.controller.offlineContactCount}/${widget.controller.contacts.length} contacts cached offline',
        subtitle:
            'Priority-ordered directory ready for phone & SMS escalation even without mobile data.',
        icon: Icons.offline_pin_outlined,
        tone: CalloraTone.success,
      ),
      const SizedBox(height: CalloraSpacing.md),
      Row(
        children: [
          Expanded(
            child: CalloraSearchField(
              controller: _searchController,
              hintText: 'Search contacts, dispatch, or phone',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: CalloraSpacing.xs),
          CalloraButton(
            label: 'Add',
            icon: CalloraIcons.add,
            variant: CalloraButtonVariant.tonal,
            onPressed: () => _openAddContactSheet(context),
          ),
        ],
      ),
      const SizedBox(height: CalloraSpacing.sm),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            CalloraFilterChip(
              label: 'All',
              selected: _selectedCategory == null,
              onSelected: () => setState(() => _selectedCategory = null),
            ),
            const SizedBox(width: CalloraSpacing.xs),
            ...ContactCategory.values.map(
              (category) => Padding(
                padding: const EdgeInsets.only(right: CalloraSpacing.xs),
                child: CalloraFilterChip(
                  label: category.label,
                  icon: CalloraIcons.forContactCategory(category),
                  selected: _selectedCategory == category,
                  onSelected: () =>
                      setState(() => _selectedCategory = category),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: CalloraSpacing.md),
      if (filtered.isEmpty)
        const CalloraStatusBanner(
          title: 'No contacts match your filter',
          subtitle: 'Clear the search text or select All categories.',
          icon: CalloraIcons.search,
          tone: CalloraTone.info,
        )
      else
        ...filtered.map(
          (contact) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
            child: CalloraCard(
              accentColor: contact.isPrimary ? colors.primary : null,
              onTap: () => _showContactActionDialog(context, contact),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CalloraIconBadge(
                        icon: CalloraIcons.forContactCategory(contact.category),
                        backgroundColor: contact.isPrimary
                            ? colors.primaryContainer
                            : colors.surfaceMuted,
                        foregroundColor: contact.isPrimary
                            ? colors.onPrimaryContainer
                            : colors.textSecondary,
                        size: 46,
                      ),
                      const SizedBox(width: CalloraSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CalloraToneChip(
                                  label: '#${contact.priority}',
                                  tone: CalloraTone.primary,
                                ),
                                const SizedBox(width: CalloraSpacing.xs),
                                Flexible(
                                  child: Text(
                                    contact.name,
                                    style: context.textTheme.titleMedium,
                                  ),
                                ),
                                if (contact.isVerified) ...[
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
                              contact.roleOrService,
                              style: context.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: CalloraSpacing.xxs),
                            Wrap(
                              spacing: CalloraSpacing.xs,
                              runSpacing: CalloraSpacing.xxs,
                              children: [
                                CalloraToneChip(
                                  label: contact.responseWindowLabel,
                                  tone: contact.isPrimary
                                      ? CalloraTone.primary
                                      : CalloraTone.info,
                                ),
                                if (contact.isAvailableOffline)
                                  const CalloraToneChip(
                                    label: 'Offline Ready',
                                    icon: Icons.offline_pin_outlined,
                                    tone: CalloraTone.success,
                                  ),
                                Text(
                                  contact.phone,
                                  style: CalloraTypography.tabularNumeric(
                                    context.textTheme.titleSmall?.copyWith(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Move priority up',
                            icon: const Icon(Icons.arrow_upward_rounded,
                                size: 18),
                            onPressed: () => widget.controller
                                .moveContactPriority(contact.id, -1),
                          ),
                          IconButton(
                            tooltip: 'Move priority down',
                            icon: const Icon(Icons.arrow_downward_rounded,
                                size: 18),
                            onPressed: () => widget.controller
                                .moveContactPriority(contact.id, 1),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (contact.assignedMemberIds.isNotEmpty) ...[
                    const SizedBox(height: CalloraSpacing.xs),
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      runSpacing: CalloraSpacing.xxs,
                      children: contact.assignedMemberIds
                          .map(
                            (id) => CalloraToneChip(
                              label: 'Assigned: ${_memberNameById(id)}',
                              icon: CalloraIcons.profile,
                              tone: CalloraTone.info,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: CalloraSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: CalloraButton(
                          label: 'Call',
                          icon: CalloraIcons.phone,
                          variant: CalloraButtonVariant.tonal,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Dialing ${contact.name} (${contact.phone})...',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: CalloraSpacing.xs),
                      Expanded(
                        child: CalloraButton(
                          label: 'SMS',
                          icon: Icons.sms_outlined,
                          variant: CalloraButtonVariant.outlined,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'SMS ready for ${contact.phone}: "${contact.smsTemplate}"',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _buildGroups(BuildContext context, bool canManageGroups) {
    final groups = widget.controller.contactGroups.where((g) {
      if (_selectedGroupType == null) return true;
      return g.type == _selectedGroupType;
    }).toList();

    return [
      if (canManageGroups)
        CalloraButton(
          label: 'Create Contact Group',
          icon: CalloraIcons.add,
          expanded: true,
          onPressed: () => _openCreateGroupSheet(context),
        )
      else
        const CalloraStatusBanner(
          title: 'Admin Group Management',
          subtitle:
              'Community Admins can create and edit neighbourhood, family, building, and volunteer groups. Switch role in Profile to test admin tools.',
          icon: Icons.lock_outline_rounded,
          tone: CalloraTone.info,
        ),
      const SizedBox(height: CalloraSpacing.md),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            CalloraFilterChip(
              label: 'All Groups',
              selected: _selectedGroupType == null,
              onSelected: () => setState(() => _selectedGroupType = null),
            ),
            const SizedBox(width: CalloraSpacing.xs),
            ...ContactGroupType.values.map(
              (t) => Padding(
                padding: const EdgeInsets.only(right: CalloraSpacing.xs),
                child: CalloraFilterChip(
                  label: t.label,
                  selected: _selectedGroupType == t,
                  onSelected: () => setState(() => _selectedGroupType = t),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: CalloraSpacing.md),
      ...groups.map((group) {
        final tone = switch (group.type) {
          ContactGroupType.neighbourhood => CalloraTone.primary,
          ContactGroupType.family => CalloraTone.warning,
          ContactGroupType.building => CalloraTone.info,
          ContactGroupType.volunteer => CalloraTone.success,
        };
        return Padding(
          padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
          child: CalloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CalloraToneChip(label: group.type.label, tone: tone),
                    const Spacer(),
                    if (canManageGroups)
                      IconButton(
                        tooltip: 'Delete group',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () =>
                            widget.controller.deleteContactGroup(group.id),
                      ),
                  ],
                ),
                const SizedBox(height: CalloraSpacing.xs),
                Text(group.name, style: context.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(group.description, style: context.textTheme.bodyMedium),
                const SizedBox(height: CalloraSpacing.sm),
                Wrap(
                  spacing: CalloraSpacing.xs,
                  runSpacing: CalloraSpacing.xs,
                  children: [
                    CalloraToneChip(
                      label: '${group.memberIds.length} members',
                      icon: CalloraIcons.community,
                      tone: CalloraTone.info,
                    ),
                    CalloraToneChip(
                      label: '${group.contactIds.length} contacts',
                      icon: CalloraIcons.contacts,
                      tone: CalloraTone.primary,
                    ),
                  ],
                ),
                if (canManageGroups) ...[
                  const SizedBox(height: CalloraSpacing.sm),
                  Text('Members', style: context.textTheme.labelMedium),
                  const SizedBox(height: CalloraSpacing.xxs),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xxs,
                    children: widget.controller.members.map((m) {
                      final inGroup = group.memberIds.contains(m.id);
                      return CalloraFilterChip(
                        label: m.fullName,
                        selected: inGroup,
                        onSelected: () => widget.controller
                            .toggleMemberInGroup(group.id, m.id),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    ];
  }
}
