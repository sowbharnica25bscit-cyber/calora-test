import 'package:callora/app/app.dart';
import 'package:callora/app/app_session_controller.dart';
import 'package:callora/core/constants/callora_features.dart';
import 'package:callora/core/navigation/app_routes.dart';
import 'package:callora/core/theme/callora_colors.dart';
import 'package:callora/core/theme/callora_theme.dart';
import 'package:callora/domain/enums/user_role.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Phase 2: Core features & Role-Based Access', () {
    test('defines all 7 Callora core features', () {
      expect(CalloraFeatures.all.length, 7);
      final ids = CalloraFeatures.all.map((f) => f.id).toSet();
      expect(
        ids,
        containsAll({
          'community_management',
          'member_profiles',
          'emergency_contacts',
          'alerts',
          'announcements',
          'location_sharing',
          'role_based_access',
        }),
      );
    });

    test('enforces permissions across UserRole levels', () {
      expect(
        UserRole.resident.hasPermission(RolePermission.createAnnouncement),
        isFalse,
      );
      expect(
        UserRole.blockCoordinator
            .hasPermission(RolePermission.createAnnouncement),
        isTrue,
      );
      expect(
        UserRole.blockCoordinator.hasPermission(RolePermission.pinAnnouncement),
        isFalse,
      );
      expect(
        UserRole.communityAdmin.hasPermission(RolePermission.pinAnnouncement),
        isTrue,
      );
      expect(
        UserRole.communityAdmin.hasPermission(RolePermission.manageMembers),
        isTrue,
      );
      expect(
        UserRole.emergencyResponder
            .hasPermission(RolePermission.viewExactLocationBeacons),
        isTrue,
      );
    });
  });

  group('Phase 4: Callora Design System', () {
    test('builds light, dark, and high-contrast themes with CalloraColorTokens',
        () {
      final light = CalloraTheme.build(brightness: Brightness.light);
      final dark = CalloraTheme.build(brightness: Brightness.dark);
      final lightHc = CalloraTheme.build(
        brightness: Brightness.light,
        highContrast: true,
      );
      final darkHc = CalloraTheme.build(
        brightness: Brightness.dark,
        highContrast: true,
      );

      expect(light.extension<CalloraColorTokens>(), CalloraColorTokens.light);
      expect(dark.extension<CalloraColorTokens>(), CalloraColorTokens.dark);
      expect(
        lightHc.extension<CalloraColorTokens>(),
        CalloraColorTokens.lightHighContrast,
      );
      expect(
        darkHc.extension<CalloraColorTokens>(),
        CalloraColorTokens.darkHighContrast,
      );
    });
  });

  group('Phase 5: Splash Screen startup resolution', () {
    testWidgets('routes unauthenticated user from Splash to AuthScreen',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: false,
        initialOnboardingComplete: false,
        splashResolveDelay: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(CalloraApp(controller: controller));
      expect(find.text('Callora'), findsOneWidget);
      expect(
        find.text('Checking authentication & onboarding status...'),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to Callora'), findsOneWidget);
    });

    testWidgets(
        'routes authenticated user without onboarding to OnboardingScreen',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: false,
        splashResolveDelay: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(CalloraApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Callora'), findsOneWidget);
      expect(find.text('Coordinate Your Local Block'), findsOneWidget);
    });

    testWidgets('routes onboarded user directly to DashboardScreen',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(CalloraApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Send Emergency SOS'), findsOneWidget);
    });

    testWidgets('shows retry UI on startup resolver failure and recovers',
        (tester) async {
      var attempts = 0;
      final controller = AppSessionController(
        startupResolver: (ctrl) async {
          attempts += 1;
          if (attempts == 1) {
            throw StateError('Simulated startup failure');
          }
          return AppRoutes.auth;
        },
      );

      await tester.pumpWidget(CalloraApp(controller: controller));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(attempts, 1);
      expect(find.text('Retry Startup'), findsOneWidget);

      await tester.tap(find.text('Retry Startup'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to Callora'), findsOneWidget);
    });
  });

  group('Phase 3: Navigation Architecture across all screens', () {
    testWidgets('guards unauthenticated /dashboard route back to AuthScreen',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: false,
        initialOnboardingComplete: false,
        splashResolveDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(
          controller: controller,
          initialRoute: AppRoutes.dashboard,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sign in to Callora'), findsOneWidget);
    });

    testWidgets(
        'navigates through Auth, Onboarding, Shell Tabs, Profile, and Settings',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: false,
        initialOnboardingComplete: false,
        splashResolveDelay: Duration.zero,
      );

      await tester.pumpWidget(CalloraApp(controller: controller));
      await tester.pumpAndSettle();

      // Auth -> Onboarding
      final continueButton = find.text('Continue to Callora');
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Callora'), findsOneWidget);

      // Onboarding -> Dashboard
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Send Emergency SOS'), findsOneWidget);

      // Dashboard -> Community -> Contacts -> Alerts
      await tester.tap(find.text('Community').last);
      await tester.pumpAndSettle();
      expect(find.text('Oakridge Mutual Aid'), findsOneWidget);

      await tester.tap(find.text('Contacts').last);
      await tester.pumpAndSettle();
      expect(find.text('Regional Emergency Dispatch'), findsOneWidget);

      await tester.tap(find.text('Alerts').last);
      await tester.pumpAndSettle();
      expect(find.text('Live Location Sharing'), findsOneWidget);

      // Shell -> Profile
      await tester.tap(find.byTooltip('Member profile'));
      await tester.pumpAndSettle();
      expect(find.text('Member Profile'), findsOneWidget);
      expect(find.text('Role-Based Access (RBAC)'), findsOneWidget);

      // Profile -> Settings & toggle Dark mode
      await tester.tap(find.byTooltip('Open Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings & Accessibility'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(controller.themeMode, ThemeMode.dark);
    });
  });
}
