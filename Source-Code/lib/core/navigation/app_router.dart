import 'package:material_ui/material_ui.dart';

import '../../app/app_session_controller.dart';
import '../../features/admin/presentation/admin_tools_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/community/presentation/community_onboarding_screen.dart';
import '../../features/diagnostics/presentation/diagnostics_screen.dart';
import '../../features/map/presentation/map_screen.dart';
import '../../features/messaging/presentation/messaging_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/offline/presentation/offline_cache_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/privacy/presentation/privacy_settings_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../shared/widgets/callora_shell_scaffold.dart';
import '../theme/callora_accessibility.dart';
import 'app_routes.dart';

/// Declarative router with authentication and onboarding guards for Callora.
class AppRouter {
  const AppRouter(this.controller);

  final AppSessionController controller;

  /// Generates a single initial route so `'/'` is never pushed beneath `'/splash'`.
  List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) {
    return [onGenerateRoute(RouteSettings(name: initialRoute))];
  }

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final requested = settings.name ?? AppRoutes.splash;
    final resolved = _guardRoute(requested);

    return PageRouteBuilder<void>(
      settings: RouteSettings(name: resolved, arguments: settings.arguments),
      pageBuilder: (context, animation, secondaryAnimation) =>
          _buildScreen(resolved),
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (context, animation, _, child) {
        final reduceMotion = CalloraAccessibility.shouldReduceMotion(
          context,
          userReduceMotion: controller.reduceMotion,
        );
        if (reduceMotion) return child;
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  String _guardRoute(String requested) {
    if (requested == AppRoutes.splash) return AppRoutes.splash;

    if (AppRoutes.authenticatedRoutes.contains(requested)) {
      if (!controller.isAuthenticated) {
        return AppRoutes.auth;
      }
      if (!controller.hasCompletedOnboarding &&
          requested != AppRoutes.communityOnboarding) {
        return AppRoutes.onboarding;
      }
      if (!controller.hasJoinedCommunity &&
          requested != AppRoutes.communityOnboarding &&
          requested != AppRoutes.settings &&
          requested != AppRoutes.profile) {
        return AppRoutes.communityOnboarding;
      }
    }

    if (requested == AppRoutes.onboarding && !controller.isAuthenticated) {
      return AppRoutes.auth;
    }

    return requested;
  }

  Widget _buildScreen(String routeName) {
    if (AppRoutes.shellRoutes.contains(routeName)) {
      return CalloraShellScaffold(
        controller: controller,
        initialTab: CalloraTab.fromRoute(routeName),
      );
    }

    return switch (routeName) {
      AppRoutes.splash => SplashScreen(controller: controller),
      AppRoutes.auth => AuthScreen(controller: controller),
      AppRoutes.onboarding => OnboardingScreen(controller: controller),
      AppRoutes.communityOnboarding =>
        CommunityOnboardingScreen(controller: controller),
      AppRoutes.profile => ProfileScreen(controller: controller),
      AppRoutes.settings => SettingsScreen(controller: controller),
      AppRoutes.notifications => NotificationsScreen(controller: controller),
      AppRoutes.messages => MessagingScreen(controller: controller),
      AppRoutes.map => MapScreen(controller: controller),
      AppRoutes.admin => AdminToolsScreen(controller: controller),
      AppRoutes.offline => OfflineCacheScreen(controller: controller),
      AppRoutes.privacy => PrivacySettingsScreen(controller: controller),
      AppRoutes.diagnostics => DiagnosticsScreen(controller: controller),
      _ => SplashScreen(controller: controller),
    };
  }
}
