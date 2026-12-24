import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../domain/models/moderation_record.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';

enum _AdminTab { members, invites, moderation, settings }

/// Phase 19: Role-based tools for community admins and moderators to manage
/// members, invitations, warnings, reports, settings, and announcement permissions.
class AdminToolsScreen extends StatefulWidget {
  const AdminToolsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<AdminToolsScreen> createState() => _AdminToolsScreenState();
}

class _AdminToolsScreenState extends State<AdminToolsScreen> {
  _AdminTab _tab = _AdminTab.members;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final canModerate = widget.controller.canModerate;
        final isAdmin =
            widget.controller.hasPermission(RolePermission.manageMembers);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin & Moderator Tools'),
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              if (!canModerate) ...[
                const CalloraStatusBanner(
                  title: 'Moderator or Admin Role Required',
                  subtitle:
                      'Switch to Block Coordinator, Community Admin, or Responder in Profile to test moderation tools.',
                  icon: Icons.lock_outline_rounded,
                  tone: CalloraTone.warning,
                ),
                const SizedBox(height: CalloraSpacing.md),
              ],
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<_AdminTab>(
                  segments: const [
                    ButtonSegment(
                      value: _AdminTab.members,
                      label: Text('Members'),
                    ),
                    ButtonSegment(
                      value: _AdminTab.invites,
                      label: Text('Invites'),
                    ),
                    ButtonSegment(
                      value: _AdminTab.moderation,
                      label: Text('Reports'),
                    ),
                    ButtonSegment(
                      value: _AdminTab.settings,
                      label: Text('Governance'),
                    ),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (sel) =>
                      setState(() => _tab = sel.first),
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              switch (_tab) {
                _AdminTab.members => _buildMembers(context, canModerate),
                _AdminTab.invites => _buildInvites(context, canModerate),
                _AdminTab.moderation => _buildModeration(context, canModerate),
                _AdminTab.settings => _buildGovernance(context, isAdmin),
              },
            ],
          ),
        );
      },
    );
  }

  Widget _buildMembers(BuildContext context, bool canModerate) {
    return Column(
      children: widget.controller.members.map((member) {
        return Padding(
          padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
          child: CalloraCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CalloraMemberAvatar(member: member),
                    const SizedBox(width: CalloraSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.fullName,
                            style: context.textTheme.titleMedium,
                          ),
                          Text(
                            member.addressOrNeighborhood,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    CalloraRoleBadge(role: member.role),
                  ],
                ),
                const SizedBox(height: CalloraSpacing.xs),
                Wrap(
                  spacing: CalloraSpacing.xs,
                  children: [
                    CalloraToneChip(
                      label: member.isVerified ? 'Verified' : 'Pending',
                      icon: CalloraIcons.verified,
                      tone: member.isVerified
                          ? CalloraTone.success
                          : CalloraTone.warning,
                    ),
                    if (canModerate)
                      TextButton(
                        onPressed: () => widget.controller
                            .toggleMemberVerification(member.id),
                        child: Text(
                          member.isVerified ? 'Revoke Verify' : 'Verify Member',
                        ),
                      ),
                    if (canModerate)
                      TextButton(
                        onPressed: () => widget.controller.issueWarning(
                          targetMemberName: member.fullName,
                          reason: 'Reminder: follow community alert guidelines.',
                        ),
                        child: const Text('Issue Warning'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInvites(BuildContext context, bool canModerate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canModerate) ...[
          CalloraButton(
            label: 'Generate New Invite Code',
            icon: CalloraIcons.add,
            expanded: true,
            onPressed: () {
              final suffix = 100 + (widget.controller.invitations.length * 37);
              widget.controller.createInvitation(
                label: 'Resident Wave Invite #$suffix',
                code: 'CAL-$suffix',
              );
            },
          ),
          const SizedBox(height: CalloraSpacing.md),
        ],
        ...widget.controller.invitations.map(
          (inv) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
            child: CalloraCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(inv.code, style: context.textTheme.titleMedium),
                        Text(inv.label, style: context.textTheme.bodyMedium),
                        Text(inv.usesLabel, style: context.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Switch(
                    value: inv.isActive,
                    onChanged: canModerate
                        ? (_) =>
                            widget.controller.toggleInvitationActive(inv.id)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeration(BuildContext context, bool canModerate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Safety Reports', style: context.textTheme.titleMedium),
        const SizedBox(height: CalloraSpacing.xs),
        ...widget.controller.reports.map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
            child: CalloraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CalloraToneChip(
                        label: r.status.label,
                        tone: r.status == ReportStatus.resolved
                            ? CalloraTone.success
                            : CalloraTone.warning,
                      ),
                      const Spacer(),
                      Text(r.timestampLabel, style: context.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: CalloraSpacing.xs),
                  Text(r.subject, style: context.textTheme.titleMedium),
                  Text(r.details, style: context.textTheme.bodyMedium),
                  Text(
                    'Reported by ${r.reportedByName}',
                    style: context.textTheme.bodySmall,
                  ),
                  if (canModerate && r.status != ReportStatus.resolved) ...[
                    const SizedBox(height: CalloraSpacing.xs),
                    CalloraButton(
                      label: r.status == ReportStatus.open
                          ? 'Start Review'
                          : 'Mark Resolved',
                      variant: CalloraButtonVariant.tonal,
                      onPressed: () =>
                          widget.controller.advanceReportStatus(r.id),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        Text('Issued Warnings', style: context.textTheme.titleMedium),
        const SizedBox(height: CalloraSpacing.xs),
        ...widget.controller.warnings.map(
          (w) => Padding(
            padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
            child: CalloraCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.targetMemberName, style: context.textTheme.titleSmall),
                  Text(w.reason, style: context.textTheme.bodyMedium),
                  Text(
                    'By ${w.issuedByName} • ${w.timestampLabel}',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGovernance(BuildContext context, bool isAdmin) {
    final gov = widget.controller.governance;
    return CalloraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Announcement Permissions & Settings',
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: CalloraSpacing.xs),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Coordinators can post announcements'),
            value: gov.coordinatorsCanPostAnnouncements,
            onChanged: isAdmin
                ? (v) => widget.controller.updateGovernanceSettings(
                      gov.copyWith(coordinatorsCanPostAnnouncements: v),
                    )
                : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Responders can post announcements'),
            value: gov.respondersCanPostAnnouncements,
            onChanged: isAdmin
                ? (v) => widget.controller.updateGovernanceSettings(
                      gov.copyWith(respondersCanPostAnnouncements: v),
                    )
                : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Residents can post announcements'),
            value: gov.residentsCanPostAnnouncements,
            onChanged: isAdmin
                ? (v) => widget.controller.updateGovernanceSettings(
                      gov.copyWith(residentsCanPostAnnouncements: v),
                    )
                : null,
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Require approval for new members'),
            value: gov.requireApprovalForNewMembers,
            onChanged: isAdmin
                ? (v) => widget.controller.updateGovernanceSettings(
                      gov.copyWith(requireApprovalForNewMembers: v),
                    )
                : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Strict chat message moderation'),
            value: gov.strictMessageModeration,
            onChanged: isAdmin
                ? (v) => widget.controller.updateGovernanceSettings(
                      gov.copyWith(strictMessageModeration: v),
                    )
                : null,
          ),
        ],
      ),
    );
  }
}
