import 'package:material_ui/material_ui.dart';

import '../theme/callora_icons.dart';

/// Canonical named routes for all nine Callora screens.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String onboarding = '/onboarding';
  static const String communityOnboarding = '/community-onboarding';
  static const String dashboard = '/dashboard';
  static const String community = '/community';
  static const String contacts = '/contacts';
  static const String alerts = '/alerts';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String messages = '/messages';
  static const String map = '/map';
  static const String admin = '/admin';
  static const String offline = '/offline';
  static const String privacy = '/privacy';
  static const String diagnostics = '/diagnostics';

  static const Set<String> shellRoutes = {
    dashboard,
    community,
    contacts,
    alerts,
  };

  static const Set<String> authenticatedRoutes = {
    communityOnboarding,
    dashboard,
    community,
    contacts,
    alerts,
    profile,
    settings,
    notifications,
    messages,
    map,
    admin,
    offline,
    privacy,
    diagnostics,
  };
}

/// Primary bottom-navigation tabs inside Callora's authenticated shell.
enum CalloraTab {
  dashboard(
    route: AppRoutes.dashboard,
    label: 'Dashboard',
    icon: CalloraIcons.dashboard,
    activeIcon: CalloraIcons.dashboardActive,
  ),
  community(
    route: AppRoutes.community,
    label: 'Community',
    icon: CalloraIcons.community,
    activeIcon: CalloraIcons.communityActive,
  ),
  contacts(
    route: AppRoutes.contacts,
    label: 'Contacts',
    icon: CalloraIcons.contacts,
    activeIcon: CalloraIcons.contactsActive,
  ),
  alerts(
    route: AppRoutes.alerts,
    label: 'Alerts',
    icon: CalloraIcons.alerts,
    activeIcon: CalloraIcons.alertsActive,
  );

  const CalloraTab({
    required this.route,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String route;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  static CalloraTab fromRoute(String? route) {
    return CalloraTab.values.firstWhere(
      (tab) => tab.route == route,
      orElse: () => CalloraTab.dashboard,
    );
  }
}
