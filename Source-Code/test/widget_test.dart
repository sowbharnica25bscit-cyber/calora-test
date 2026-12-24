import 'package:callora/app/app.dart';
import 'package:callora/app/app_session_controller.dart';
import 'package:callora/core/constants/callora_features.dart';
import 'package:callora/core/navigation/app_routes.dart';
import 'package:callora/core/theme/callora_colors.dart';
import 'package:callora/core/theme/callora_theme.dart';
import 'package:callora/domain/enums/user_role.dart';
import 'package:callora/domain/models/alert_item.dart';
import 'package:callora/domain/models/announcement.dart';
import 'package:callora/domain/models/contact_group.dart';
import 'package:callora/domain/models/map_location.dart';
import 'package:callora/domain/models/member_profile.dart';
import 'package:callora/domain/models/message_item.dart';
import 'package:callora/domain/models/moderation_record.dart';
import 'package:callora/domain/models/push_notification_item.dart';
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
        authOperationDelay: Duration.zero,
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
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(CalloraApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Callora'), findsOneWidget);
      expect(find.text('Local Community Coordination'), findsOneWidget);
    });

    testWidgets('routes onboarded user directly to DashboardScreen',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: const Duration(milliseconds: 50),
        authOperationDelay: Duration.zero,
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
        authOperationDelay: Duration.zero,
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

  group('Phase 6: Onboarding Flow', () {
    testWidgets(
        'walks through all 3 onboarding topics into Community Onboarding',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: false,
        initialCommunityJoined: false,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(
          controller: controller,
          initialRoute: AppRoutes.onboarding,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Local Community Coordination'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Contact Management'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Safety Alerts & Location Sharing'), findsOneWidget);
      await tester.tap(find.text('Choose Community'));
      await tester.pumpAndSettle();

      expect(find.text('Join or Create Community'), findsOneWidget);
    });
  });

  group('Phase 7: Authentication Flows', () {
    testWidgets(
        'handles email/password errors, password recovery, phone OTP, and Google flows',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: false,
        initialOnboardingComplete: false,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(controller: controller, initialRoute: AppRoutes.auth),
      );
      await tester.pumpAndSettle();

      // Trigger invalid password error handling
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'wrongpass',
      );
      await tester.ensureVisible(find.text('Sign In with Email'));
      await tester.tap(find.text('Sign In with Email'));
      await tester.pumpAndSettle();
      expect(find.text('Authentication Error'), findsOneWidget);

      // Password recovery dialog
      await tester.ensureVisible(find.text('Forgot Password?'));
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset Password'), findsOneWidget);
      await tester.tap(find.text('Send Reset Link'));
      await tester.pumpAndSettle();
      expect(find.text('Recovery Email Sent'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Phone OTP flow with error then valid OTP
      final phoneTab = find.text('Phone');
      await tester.scrollUntilVisible(
        phoneTab,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(phoneTab);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Send OTP Code'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Send OTP Code'));
      await tester.pumpAndSettle();
      expect(find.text('Verification Update'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, '6-Digit Verification Code'),
        '000000',
      );
      await tester.scrollUntilVisible(
        find.text('Verify Code & Sign In'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Verify Code & Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Authentication Error'), findsOneWidget);

      // Google Sign-In flow (error simulation then success)
      final googleTab = find.text('Google');
      await tester.scrollUntilVisible(
        googleTab,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(googleTab);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Simulate Connection Error'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Simulate Connection Error'));
      await tester.pumpAndSettle();
      expect(find.text('Authentication Error'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Continue with Google'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();
      expect(controller.isAuthenticated, isTrue);
      expect(controller.authProviderLabel, 'Google');
    });
  });

  group('Phase 8: Community Onboarding', () {
    test('parses invite codes from invitation links', () {
      expect(
        AppSessionController.extractInviteCode(
          'https://callora.app/join/CED-118',
        ),
        'CED-118',
      );
      expect(
        AppSessionController.extractInviteCode('oak-402'),
        'OAK-402',
      );
    });

    testWidgets('joins via invite link, searches hubs, and creates a community',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        initialCommunityJoined: false,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(
          controller: controller,
          initialRoute: AppRoutes.communityOnboarding,
        ),
      );
      await tester.pumpAndSettle();

      // Join via sample invitation link
      await tester.tap(find.text('Use link callora.app/join/CED-118'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Join Community'));
      await tester.pumpAndSettle();

      expect(controller.hasJoinedCommunity, isTrue);
      expect(controller.activeCommunity.inviteCode, 'CED-118');
      expect(find.text('Send Emergency SOS'), findsOneWidget);

      // Let the confirmation SnackBar auto-dismiss before switching hubs.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Re-open Community Onboarding via Switch Hub and test Create flow
      await tester.tap(find.text('Switch Hub'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Community Name'),
        'Willow Park Mutual Aid',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Neighborhood / Sector'),
        'Sector 9 • Willow Park',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Neighborhood emergency radio and outage coordination hub.',
      );
      await tester.scrollUntilVisible(
        find.text('Create & Enter Community'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.text('Create & Enter Community')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create & Enter Community'));
      await tester.pumpAndSettle();

      expect(controller.activeCommunity.name, 'Willow Park Mutual Aid');
      expect(controller.currentRole, UserRole.communityAdmin);
      expect(find.text('Send Emergency SOS'), findsOneWidget);
    });
  });

  group('Phase 9: Editable Member Profiles & Privacy Settings', () {
    testWidgets('edits profile fields and updates privacy settings',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(controller: controller, initialRoute: AppRoutes.profile),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Aarav K. Menon',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Address or Neighborhood'),
        'Willow Lane • House 12',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Emergency Relationship'),
        'Sister — Kavya Menon (+1 555-311-2200)',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Medical Notes'),
        'O-positive • Epinephrine auto-injector in hallway',
      );
      await tester.scrollUntilVisible(
        find.text('Responder Blue'),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Responder Blue'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Save Profile'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.text('Save Profile')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Profile'));
      await tester.pumpAndSettle();

      expect(controller.currentUser.fullName, 'Aarav K. Menon');
      expect(
        controller.currentUser.addressOrNeighborhood,
        'Willow Lane • House 12',
      );
      expect(
        controller.currentUser.photoPreset,
        ProfilePhotoPreset.cobaltResponder,
      );
      expect(find.text('Member profile updated.'), findsOneWidget);

      final sharePhoneSwitch = find.widgetWithText(
        SwitchListTile,
        'Share phone number with neighbors',
      );
      await tester.scrollUntilVisible(
        sharePhoneSwitch,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(sharePhoneSwitch),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(sharePhoneSwitch);
      await tester.pumpAndSettle();
      expect(controller.currentUser.privacy.sharePhoneWithNeighbors, isFalse);
    });
  });

  group('Phase 3 & Phase 10: Navigation & Community Dashboard', () {
    testWidgets('guards unauthenticated /dashboard route back to AuthScreen',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: false,
        initialOnboardingComplete: false,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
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
        'displays Dashboard sections and navigates across all Callora screens',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: false,
        initialOnboardingComplete: false,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(CalloraApp(controller: controller));
      await tester.pumpAndSettle();

      // Phase 7 Email Sign-In -> Phase 6 Onboarding
      await tester.ensureVisible(find.text('Sign In with Email'));
      await tester.tap(find.text('Sign In with Email'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Callora'), findsOneWidget);

      // Phase 6 Skip -> Phase 8 Community Onboarding -> Join OAK-402 -> Phase 10 Dashboard
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Join or Create Community'), findsOneWidget);
      await tester.tap(find.text('Use code OAK-402'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Join Community'));
      await tester.pumpAndSettle();

      // Verify Phase 10 Dashboard sections
      expect(find.text('Send Emergency SOS'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);

      // Let join confirmation SnackBar dismiss before interacting with Dashboard chips.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Toggle member status right on Dashboard
      await tester.scrollUntilVisible(
        find.text('On Duty'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('On Duty'));
      await tester.pumpAndSettle();
      expect(controller.currentUser.availability, AvailabilityStatus.onDuty);

      await tester.scrollUntilVisible(
        find.text('Community Announcements'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Community Announcements'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Recent Alerts'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Recent Alerts'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Emergency Contacts'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Emergency Contacts'), findsOneWidget);

      // Shell tabs: Community -> Contacts -> Alerts
      await tester.tap(find.text('Community').last);
      await tester.pumpAndSettle();
      expect(find.text('Oakridge Mutual Aid'), findsOneWidget);

      await tester.tap(find.text('Contacts').last);
      await tester.pumpAndSettle();
      expect(find.text('Regional Emergency Dispatch'), findsOneWidget);

      await tester.tap(find.text('Alerts').last);
      await tester.pumpAndSettle();
      expect(find.text('Live Location Sharing'), findsOneWidget);

      // Profile & Settings
      await tester.tap(find.byTooltip('Member profile'));
      await tester.pumpAndSettle();
      expect(find.text('Member Profile'), findsOneWidget);

      await tester.tap(find.byTooltip('Open Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings & Accessibility'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(controller.themeMode, ThemeMode.dark);
    });
  });

  group('Phases 11-15: Contacts, Groups, Announcements, Alerts & Push', () {
    test(
        'supports contact priority ordering, offline flag, member assignment, and admin groups',
        () {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      // Phase 11: reorder priority, toggle offline cache, assign member
      final secondId = controller.contacts[1].id;
      controller.moveContactPriority(secondId, -1);
      final moved = controller.contacts.firstWhere((c) => c.id == secondId);
      expect(moved.priority, 1);

      final beforeOffline = controller.offlineContactCount;
      controller.toggleContactOfflineAvailability(secondId);
      expect(controller.offlineContactCount, beforeOffline - 1);

      controller.toggleMemberAssignmentForContact(secondId, 'mem-005');
      expect(
        controller.contacts
            .firstWhere((c) => c.id == secondId)
            .assignedMemberIds,
        contains('mem-005'),
      );

      // Phase 12: non-admin cannot create group; admin can
      final denied = controller.createContactGroup(
        name: 'Denied Group',
        type: ContactGroupType.volunteer,
        description: 'Should fail for non-admin',
      );
      expect(denied, isNull);

      controller.switchRole(UserRole.communityAdmin);
      final created = controller.createContactGroup(
        name: 'Block B Volunteers',
        type: ContactGroupType.volunteer,
        description: 'Emergency support team for Block B.',
        memberIds: ['mem-001', 'mem-002'],
        contactIds: ['ec-001'],
      );
      expect(created, isNotNull);
      expect(created!.type, ContactGroupType.volunteer);
    });

    test(
        'supports announcement media/scheduling/read state, alert confirmation, and push notifications',
        () {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      // Phase 13: create scheduled announcement with media and track read state
      final initialUnreadNotices = controller.unreadAnnouncementCount;
      expect(initialUnreadNotices, greaterThan(0));
      controller.createAnnouncement(
        title: 'Generator Fuel Delivery',
        body: 'Tanker arriving at north service road.',
        category: AnnouncementCategory.maintenance,
        imageCaption: 'North Service Road Map',
        scheduledForLabel: 'Friday, 09:00',
      );
      expect(controller.announcements.first.isScheduled, isTrue);
      expect(controller.announcements.first.hasMedia, isTrue);
      controller.markAllAnnouncementsRead();
      expect(controller.unreadAnnouncementCount, 0);

      // Phase 14: alert with instructions, affected member & confirmation
      controller.broadcastAlert(
        title: 'Elevator stall in Block C',
        description: 'Technician en route.',
        severity: AlertSeverity.urgent,
        zoneLabel: 'Maple Court • Block C',
        instructions: 'Use stairwell B and keep corridor clear.',
        affectedMemberName: 'Unit 4B Household',
      );
      final alert = controller.alerts.first;
      expect(alert.instructions, contains('stairwell B'));
      expect(alert.affectedMemberName, 'Unit 4B Household');
      expect(alert.confirmedByNames, contains(controller.currentUser.fullName));

      // Phase 15: push notifications respect channel preferences
      final beforeNotifs = controller.notifications.length;
      controller.sendSimulatedNotification(NotificationCategory.groupMessage);
      expect(controller.notifications.length, beforeNotifs + 1);

      controller.updateNotificationPreferences(
        controller.notificationPreferences.copyWith(groupMessages: false),
      );
      controller.sendSimulatedNotification(NotificationCategory.groupMessage);
      expect(controller.notifications.length, beforeNotifs + 1);

      controller.markAllNotificationsRead();
      expect(controller.unreadNotificationCount, 0);
    });

    testWidgets(
        'renders Contacts/Groups, Notifications center, and Alert confirmation UI',
        (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(controller: controller, initialRoute: AppRoutes.contacts),
      );
      await tester.pumpAndSettle();
      expect(find.text('Directory'), findsOneWidget);
      expect(find.text('Contact Groups'), findsOneWidget);
      expect(find.text('SMS'), findsWidgets);

      await tester.tap(find.text('Contact Groups'));
      await tester.pumpAndSettle();
      expect(find.text('Sector 4 Neighbourhood Watch'), findsOneWidget);

      await tester.tap(find.byTooltip('Push notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Push Notifications'), findsOneWidget);
      expect(find.text('Push Channel Preferences'), findsOneWidget);
    });
  });

  group('Phases 16-20: Messaging, Map, Safety Status, Admin & Offline', () {
    test('supports messaging, moderation, map pins, safety-check escalation, admin tools, and offline cache', () {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      // Phase 16: send message with image caption and moderate
      final threadId = controller.messageThreads.first.id;
      final beforeMsgs = controller.messagesForThread(threadId).length;
      controller.sendMessage(
        threadId: threadId,
        text: 'North gate lighting is restored.',
        imageCaption: 'North Gate Photo',
      );
      final sent = controller.messagesForThread(threadId).last;
      expect(controller.messagesForThread(threadId).length, beforeMsgs + 1);
      expect(sent.hasImage, isTrue);
      controller.moderateMessage(sent.id, MessageModerationStatus.flagged);
      expect(
        controller.messagesForThread(threadId).last.moderationStatus,
        MessageModerationStatus.flagged,
      );

      // Phase 17: add map pin
      final beforePins = controller.mapPins.length;
      controller.addMapPin(
        title: 'Gate C Muster Zone',
        type: MapLocationType.meetingPoint,
        description: 'East block headcount location.',
        zoneLabel: 'Maple Court East',
      );
      expect(controller.mapPins.length, beforePins + 1);

      // Phase 18: safety check-in escalates alert when marked Need Assistance
      final beforeAlerts = controller.alerts.length;
      controller.updateSafetyStatus(SafetyCheckStatus.needAssistance);
      expect(controller.currentUser.safetyStatus, SafetyCheckStatus.needAssistance);
      expect(controller.alerts.length, beforeAlerts + 1);
      controller.updateSafetyStatus(SafetyCheckStatus.safe);
      expect(controller.currentUser.safetyStatus, SafetyCheckStatus.safe);

      // Phase 19: admin & moderator tools
      controller.switchRole(UserRole.communityAdmin);
      final beforeInvites = controller.invitations.length;
      controller.createInvitation(label: 'Block D', code: 'BLK-444');
      expect(controller.invitations.length, beforeInvites + 1);

      final beforeWarnings = controller.warnings.length;
      controller.issueWarning(targetMemberName: 'David Okafor', reason: 'Off-topic alert');
      expect(controller.warnings.length, beforeWarnings + 1);

      final reportId = controller.reports.first.id;
      controller.advanceReportStatus(reportId);
      expect(
        controller.reports.firstWhere((r) => r.id == reportId).status,
        ReportStatus.reviewing,
      );

      controller.updateGovernanceSettings(
        controller.governance.copyWith(residentsCanPostAnnouncements: true),
      );
      expect(controller.governance.residentsCanPostAnnouncements, isTrue);

      // Phase 20: offline cache sync and clear
      controller.syncOfflineCache();
      expect(controller.offlineCache.estimatedSizeKb, greaterThan(0));
      controller.toggleSimulatedOfflineMode();
      expect(controller.offlineCache.isOfflineModeSimulated, isTrue);
      controller.clearOfflineCache();
      expect(controller.offlineCache.estimatedSizeKb, 0);
    });

    testWidgets('renders Messaging, Safety Map, Admin Tools, and Offline Cache screens', (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(
          key: const ValueKey('messages'),
          controller: controller,
          initialRoute: AppRoutes.messages,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Community Messaging'), findsOneWidget);

      await tester.pumpWidget(
        CalloraApp(
          key: const ValueKey('map'),
          controller: controller,
          initialRoute: AppRoutes.map,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Community Safety Map'), findsOneWidget);
      expect(find.text('Oakridge Courtyard Assembly'), findsOneWidget);

      await tester.pumpWidget(
        CalloraApp(
          key: const ValueKey('admin'),
          controller: controller,
          initialRoute: AppRoutes.admin,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Admin & Moderator Tools'), findsOneWidget);

      await tester.pumpWidget(
        CalloraApp(
          key: const ValueKey('offline'),
          controller: controller,
          initialRoute: AppRoutes.offline,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Offline & Local Storage'), findsOneWidget);
      expect(find.text('Sync & Refresh Offline Snapshot'), findsOneWidget);
    });
  });
}
