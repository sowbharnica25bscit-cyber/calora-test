import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/models/community.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

enum _CommunitySetupMode { joinCodeOrLink, searchHubs, createCommunity }

/// Phase 8: Community onboarding allowing members to join via invite code,
/// invitation link, or neighborhood search, or create a new local community.
class CommunityOnboardingScreen extends StatefulWidget {
  const CommunityOnboardingScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<CommunityOnboardingScreen> createState() =>
      _CommunityOnboardingScreenState();
}

class _CommunityOnboardingScreenState extends State<CommunityOnboardingScreen> {
  final _codeOrLinkController = TextEditingController();
  final _searchController = TextEditingController();
  final _createFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _zoneController = TextEditingController();
  final _descController = TextEditingController();
  final _customCodeController = TextEditingController();

  _CommunitySetupMode _mode = _CommunitySetupMode.joinCodeOrLink;
  String? _errorMessage;

  @override
  void dispose() {
    _codeOrLinkController.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _zoneController.dispose();
    _descController.dispose();
    _customCodeController.dispose();
    super.dispose();
  }

  void _enterDashboardWithNotice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.dashboard,
      (_) => false,
    );
  }

  void _joinByCodeOrLink() {
    setState(() => _errorMessage = null);
    final result =
        widget.controller.joinCommunityByCodeOrLink(_codeOrLinkController.text);
    if (!result.isSuccess) {
      setState(() => _errorMessage = result.message);
      return;
    }
    _enterDashboardWithNotice(
      result.message ?? 'Joined ${widget.controller.activeCommunity.name}',
    );
  }

  void _joinFromSearch(Community community) {
    widget.controller.joinCommunity(community);
    _enterDashboardWithNotice('Joined ${community.name}');
  }

  void _createCommunity() {
    if (!(_createFormKey.currentState?.validate() ?? false)) return;
    final created = widget.controller.createCommunity(
      name: _nameController.text,
      zoneLabel: _zoneController.text,
      description: _descController.text,
      inviteCode: _customCodeController.text,
    );
    _enterDashboardWithNotice(
      'Created ${created.name} (Code ${created.inviteCode})',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join or Create Community'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: CalloraSpacing.screenPadding,
              children: [
                CalloraStatusBanner(
                  title: 'Connect with your neighborhood hub',
                  subtitle:
                      'Join an existing Callora group with an invite code, invitation link, or search, or start a new community.',
                  icon: CalloraIcons.community,
                  tone: CalloraTone.primary,
                ),
                const SizedBox(height: CalloraSpacing.md),
                SegmentedButton<_CommunitySetupMode>(
                  segments: const [
                    ButtonSegment(
                      value: _CommunitySetupMode.joinCodeOrLink,
                      icon: Icon(Icons.qr_code_rounded),
                      label: Text('Code / Link'),
                    ),
                    ButtonSegment(
                      value: _CommunitySetupMode.searchHubs,
                      icon: Icon(CalloraIcons.search),
                      label: Text('Search'),
                    ),
                    ButtonSegment(
                      value: _CommunitySetupMode.createCommunity,
                      icon: Icon(CalloraIcons.add),
                      label: Text('Create'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) => setState(() {
                    _mode = selection.first;
                    _errorMessage = null;
                  }),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: CalloraSpacing.md),
                  CalloraStatusBanner(
                    title: 'Community Lookup Failed',
                    subtitle: _errorMessage!,
                    icon: Icons.error_outline_rounded,
                    tone: CalloraTone.emergency,
                  ),
                ],
                const SizedBox(height: CalloraSpacing.md),
                switch (_mode) {
                  _CommunitySetupMode.joinCodeOrLink => _buildCodeAndLinkView(),
                  _CommunitySetupMode.searchHubs => _buildSearchView(),
                  _CommunitySetupMode.createCommunity => _buildCreateView(),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCodeAndLinkView() {
    return CalloraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Join via Invite Code or Link',
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: CalloraSpacing.xs),
          Text(
            'Paste a neighborhood invite code (e.g. OAK-402) or invitation URL.',
            style: context.textTheme.bodyMedium,
          ),
          const SizedBox(height: CalloraSpacing.md),
          CalloraTextField(
            label: 'Invite Code or Invitation Link',
            hintText: 'OAK-402 or https://callora.app/join/CED-118',
            prefixIcon: Icons.link_rounded,
            controller: _codeOrLinkController,
          ),
          const SizedBox(height: CalloraSpacing.sm),
          Wrap(
            spacing: CalloraSpacing.xs,
            runSpacing: CalloraSpacing.xs,
            children: [
              ActionChip(
                label: const Text('Use code OAK-402'),
                onPressed: () =>
                    setState(() => _codeOrLinkController.text = 'OAK-402'),
              ),
              ActionChip(
                label: const Text('Use link callora.app/join/CED-118'),
                onPressed: () => setState(
                  () => _codeOrLinkController.text =
                      'https://callora.app/join/CED-118',
                ),
              ),
            ],
          ),
          const SizedBox(height: CalloraSpacing.md),
          CalloraButton(
            label: 'Join Community',
            icon: Icons.group_add_rounded,
            expanded: true,
            onPressed: _joinByCodeOrLink,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchView() {
    final query = _searchController.text.trim().toLowerCase();
    final matches = widget.controller.knownCommunities.where((c) {
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query) ||
          c.zoneLabel.toLowerCase().contains(query) ||
          c.inviteCode.toLowerCase().contains(query) ||
          c.description.toLowerCase().contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalloraSearchField(
          controller: _searchController,
          hintText: 'Search neighborhood, sector, or hub name',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: CalloraSpacing.md),
        if (matches.isEmpty)
          const CalloraStatusBanner(
            title: 'No matching communities',
            subtitle:
                'Try another neighborhood keyword or create a new community hub.',
            icon: CalloraIcons.search,
            tone: CalloraTone.info,
          )
        else
          ...matches.map(
            (community) => Padding(
              padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
              child: CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            community.name,
                            style: context.textTheme.titleMedium,
                          ),
                        ),
                        if (community.isVerified)
                          const CalloraToneChip(
                            label: 'Verified',
                            icon: CalloraIcons.verified,
                            tone: CalloraTone.success,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${community.zoneLabel} • Code ${community.inviteCode}',
                      style: context.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      community.description,
                      style: context.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    Row(
                      children: [
                        CalloraToneChip(
                          label: '${community.memberCount} members',
                          tone: CalloraTone.primary,
                        ),
                        const SizedBox(width: CalloraSpacing.xs),
                        CalloraToneChip(
                          label:
                              '${community.activeCoordinatorCount} coordinators',
                          tone: CalloraTone.info,
                        ),
                        const Spacer(),
                        CalloraButton(
                          label: 'Join',
                          variant: CalloraButtonVariant.tonal,
                          onPressed: () => _joinFromSearch(community),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCreateView() {
    return CalloraCard(
      child: Form(
        key: _createFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Create a New Neighborhood Hub',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: CalloraSpacing.xs),
            Text(
              'Creators start as Community Admin with invite code sharing and coordinator management.',
              style: context.textTheme.bodySmall,
            ),
            const SizedBox(height: CalloraSpacing.md),
            CalloraTextField(
              label: 'Community Name',
              hintText: 'e.g. Willow Park Mutual Aid',
              prefixIcon: CalloraIcons.community,
              controller: _nameController,
              validator: (v) {
                if (v == null || v.trim().length < 3) {
                  return 'Enter at least 3 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Neighborhood / Sector',
              hintText: 'e.g. Sector 9 • Willow Park East',
              prefixIcon: CalloraIcons.locationZone,
              controller: _zoneController,
              validator: (v) {
                if (v == null || v.trim().length < 3) {
                  return 'Enter neighborhood or sector label';
                }
                return null;
              },
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Description',
              hintText: 'Coordination goals, check-in protocols, or boundaries',
              maxLines: 3,
              controller: _descController,
              validator: (v) {
                if (v == null || v.trim().length < 8) {
                  return 'Add a brief description';
                }
                return null;
              },
            ),
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: 'Custom Invite Code (optional)',
              hintText: 'Leave blank to auto-generate',
              prefixIcon: Icons.vpn_key_outlined,
              controller: _customCodeController,
            ),
            const SizedBox(height: CalloraSpacing.md),
            CalloraButton(
              label: 'Create & Enter Community',
              icon: CalloraIcons.add,
              expanded: true,
              onPressed: _createCommunity,
            ),
          ],
        ),
      ),
    );
  }
}
