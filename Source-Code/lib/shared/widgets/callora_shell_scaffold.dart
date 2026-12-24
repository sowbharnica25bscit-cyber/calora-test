import 'package:material_ui/material_ui.dart';

import '../../app/app_session_controller.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/callora_icons.dart';
import '../../core/theme/callora_spacing.dart';
import '../../core/theme/callora_theme.dart';
import '../../domain/enums/user_role.dart';
import '../../features/alerts/presentation/alerts_screen.dart';
import '../../features/community/presentation/community_screen.dart';
import '../../features/contacts/presentation/contacts_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';

/// Main authenticated navigation shell hosting Dashboard, Community, Contacts,
/// and Alerts tabs with persistent access to Profile and Settings.
class CalloraShellScaffold extends StatefulWidget {
  const CalloraShellScaffold({
    super.key,
    required this.controller,
    this.initialTab = CalloraTab.dashboard,
  });

  final AppSessionController controller;
  final CalloraTab initialTab;

  @override
  State<CalloraShellScaffold> createState() => _CalloraShellScaffoldState();
}

class _CalloraShellScaffoldState extends State<CalloraShellScaffold> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTab.index;
  }

  void _selectTab(CalloraTab tab) {
    if (_selectedIndex == tab.index) return;
    setState(() => _selectedIndex = tab.index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final colors = context.calloraColors;
        final activeAlertCount = widget.controller.activeAlertCount;
        final currentTab = CalloraTab.values[_selectedIndex];
        final isWide = MediaQuery.sizeOf(context).width >= 840;

        final tabs = <Widget>[
          DashboardScreen(
            controller: widget.controller,
            onNavigateTab: _selectTab,
          ),
          CommunityScreen(controller: widget.controller),
          ContactsScreen(controller: widget.controller),
          AlertsScreen(controller: widget.controller),
        ];

        return Scaffold(
          appBar: AppBar(
            titleSpacing: CalloraSpacing.md,
            title: Row(
              children: [
                CalloraIconBadge(
                  icon: CalloraIcons.brandBeacon,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  size: 36,
                  iconSize: 20,
                ),
                const SizedBox(width: CalloraSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentTab.label,
                        style: context.textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${widget.controller.activeCommunity.name} • ${widget.controller.currentRole.shortLabel}',
                        style: context.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Push notifications',
                icon: widget.controller.unreadNotificationCount > 0
                    ? Badge.count(
                        count: widget.controller.unreadNotificationCount,
                        child: const Icon(Icons.notifications_outlined),
                      )
                    : const Icon(Icons.notifications_outlined),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.notifications);
                },
              ),
              IconButton(
                tooltip: 'Member profile',
                icon: const Icon(CalloraIcons.profile),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.profile);
                },
              ),
              IconButton(
                tooltip: 'Settings & accessibility',
                icon: const Icon(CalloraIcons.settings),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.settings);
                },
              ),
              const SizedBox(width: CalloraSpacing.xs),
            ],
          ),
          body: Row(
            children: [
              if (isWide)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      _selectTab(CalloraTab.values[i]),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: colors.surface,
                  destinations: CalloraTab.values.map((tab) {
                    return NavigationRailDestination(
                      icon: _TabIcon(
                        icon: tab.icon,
                        badgeCount:
                            tab == CalloraTab.alerts ? activeAlertCount : 0,
                      ),
                      selectedIcon: _TabIcon(
                        icon: tab.activeIcon,
                        badgeCount:
                            tab == CalloraTab.alerts ? activeAlertCount : 0,
                      ),
                      label: Text(tab.label),
                    );
                  }).toList(),
                ),
              if (isWide) const VerticalDivider(width: 1),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: tabs,
                ),
              ),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      _selectTab(CalloraTab.values[i]),
                  destinations: CalloraTab.values.map((tab) {
                    return NavigationDestination(
                      icon: _TabIcon(
                        icon: tab.icon,
                        badgeCount:
                            tab == CalloraTab.alerts ? activeAlertCount : 0,
                      ),
                      selectedIcon: _TabIcon(
                        icon: tab.activeIcon,
                        badgeCount:
                            tab == CalloraTab.alerts ? activeAlertCount : 0,
                      ),
                      label: tab.label,
                    );
                  }).toList(),
                ),
        );
      },
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({required this.icon, required this.badgeCount});

  final IconData icon;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    if (badgeCount <= 0) return Icon(icon);
    return Badge.count(
      count: badgeCount,
      child: Icon(icon),
    );
  }
}
