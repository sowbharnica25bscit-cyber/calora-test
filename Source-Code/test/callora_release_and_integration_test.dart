import 'package:callora/app/app.dart';
import 'package:callora/app/app_session_controller.dart';
import 'package:callora/core/l10n/callora_localizations.dart';
import 'package:callora/core/navigation/app_routes.dart';
import 'package:callora/core/services/callora_error_and_analytics.dart';
import 'package:callora/domain/enums/user_role.dart';
import 'package:callora/domain/models/alert_item.dart';
import 'package:callora/domain/models/announcement.dart';
import 'package:callora/domain/models/emergency_contact.dart';
import 'package:callora/domain/models/member_profile.dart';
import 'package:callora/domain/models/message_item.dart';
import 'package:callora/shared/widgets/callora_state_views.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Privacy and Permissions', () {
    test('updates field-level visibility, family/community toggles, and notification permissions', () {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      final updated = controller.currentUser.privacy.copyWith(
        phoneVisibility: VisibilityScope.familyOnly,
        addressVisibility: VisibilityScope.privateOnly,
        locationVisibility: VisibilityScope.privateOnly,
        medicalVisibility: VisibilityScope.coordinatorsAndFamily,
        familyVisibilityEnabled: false,
        communityVisibilityEnabled: false,
        allowEmergencyNotifications: true,
        allowGroupNotifications: false,
        allowAnnouncementNotifications: false,
        shareLiveLocation: false,
      );

      controller.updatePrivacySettings(updated);

      expect(controller.currentUser.privacy.phoneVisibility, VisibilityScope.familyOnly);
      expect(controller.currentUser.privacy.addressVisibility, VisibilityScope.privateOnly);
      expect(controller.currentUser.privacy.familyVisibilityEnabled, isFalse);
      expect(controller.currentUser.privacy.communityVisibilityEnabled, isFalse);
      expect(controller.locationShare.isActive, isFalse);
      expect(controller.notificationPreferences.groupMessages, isFalse);
      expect(controller.notificationPreferences.announcements, isFalse);
      expect(controller.notificationPreferences.emergencyAlerts, isTrue);
    });

    testWidgets('renders Privacy & Permissions screen and updates scopes', (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(controller: controller, initialRoute: AppRoutes.privacy),
      );
      await tester.pumpAndSettle();

      expect(find.text('Privacy & Permissions'), findsOneWidget);
      expect(find.text('Family Group Visibility'), findsOneWidget);
      expect(find.text('Community Directory Visibility'), findsOneWidget);

      await tester.tap(find.text('Family Group Visibility'));
      await tester.pumpAndSettle();
      expect(controller.currentUser.privacy.familyVisibilityEnabled, isFalse);
    });
  });

  group('Accessibility and Internationalization (i18n & RTL)', () {
    test('provides localized strings and RTL direction for Arabic', () {
      expect(CalloraLanguage.english.isRtl, isFalse);
      expect(CalloraLanguage.arabic.isRtl, isTrue);
      expect(CalloraLanguage.arabic.textDirection, TextDirection.rtl);

      final ar = CalloraStrings.of(CalloraLanguage.arabic);
      expect(ar.dashboard, 'لوحة التحكم');
      expect(ar.privacyTitle, 'الخصوصية والأذونات');

      final es = CalloraStrings.of(CalloraLanguage.spanish);
      expect(es.dashboard, 'Panel');
    });

    testWidgets('switches app Directionality to RTL when Arabic is selected', (tester) async {
      final controller = AppSessionController(
        initialAuthenticated: true,
        initialOnboardingComplete: true,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      await tester.pumpWidget(
        CalloraApp(controller: controller, initialRoute: AppRoutes.settings),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('العربية (AR)'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('العربية (AR)'));
      await tester.pumpAndSettle();

      expect(controller.language, CalloraLanguage.arabic);
      final dir = tester.widget<Directionality>(
        find.byWidgetPredicate(
          (w) => w is Directionality && w.textDirection == TextDirection.rtl,
        ).first,
      );
      expect(dir.textDirection, TextDirection.rtl);
      expect(find.text('الإعدادات وإمكانية الوصول'), findsOneWidget);
    });
  });

  group('Error Handling, State Views, and Privacy-Conscious Analytics', () {
    test('redacts emails and phone numbers in event logs and crash reports', () {
      final analytics = CalloraAnalyticsService();
      analytics.logEvent(
        'contact_lookup',
        summary: 'Dialed +1 (555) 987-6543 for resident@example.com',
      );
      expect(analytics.events.first.summary, isNot(contains('resident@example.com')));
      expect(analytics.events.first.summary, isNot(contains('987-6543')));
      expect(analytics.events.first.summary, contains('[redacted-email]'));
      expect(analytics.events.first.summary, contains('[redacted-phone]'));

      analytics.recordError(
        StateError('Failed sync for admin@callora.app'),
        StackTrace.current,
        contextLabel: 'sync_worker',
      );
      expect(analytics.crashReports.length, 1);
      expect(analytics.crashReports.first.message, contains('[redacted-email]'));

      analytics.setAnalyticsEnabled(false);
      final countBefore = analytics.events.length;
      analytics.logEvent('muted_info_event');
      expect(analytics.events.length, countBefore);
    });

    testWidgets('renders loading, empty, and error state views with retry', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const CalloraLoadingView(message: 'Syncing alerts...'),
                const CalloraEmptyStateView(
                  icon: Icons.inbox_outlined,
                  title: 'No items',
                  message: 'Nothing cached yet.',
                ),
                CalloraErrorStateView(
                  title: 'Network down',
                  message: 'Switch to offline mode.',
                  onRetry: () => retried = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Syncing alerts...'), findsOneWidget);
      expect(find.text('No items'), findsOneWidget);
      expect(find.text('Network down'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      expect(retried, isTrue);
    });
  });

  group('End-to-End Integration Flow', () {
    test('covers auth, community joining, contacts, announcements, alerts, messaging, and offline cache', () async {
      final controller = AppSessionController(
        initialAuthenticated: false,
        initialOnboardingComplete: false,
        initialCommunityJoined: false,
        splashResolveDelay: Duration.zero,
        authOperationDelay: Duration.zero,
      );

      // 1. Authentication
      final authResult = await controller.signInWithEmail(
        email: 'maya.patel@oakridge.org',
        password: 'StrongPassword1',
        role: UserRole.communityAdmin,
      );
      expect(authResult.isSuccess, isTrue);
      expect(controller.isAuthenticated, isTrue);

      // 2. Onboarding + Community joining via invite link
      controller.completeOnboarding();
      final joinResult = controller.joinCommunityByCodeOrLink(
        'https://callora.app/join/OAK-402',
      );
      expect(joinResult.isSuccess, isTrue);
      expect(controller.hasJoinedCommunity, isTrue);

      // 3. Emergency contacts
      controller.addEmergencyContact(
        name: 'Dr. Kavita Rao',
        roleOrService: 'Neighborhood Physician',
        phone: '+1 (555) 441-2200',
        category: ContactCategory.medical,
        isPrimary: true,
        isAvailableOffline: true,
      );
      expect(controller.contacts.any((c) => c.name == 'Dr. Kavita Rao'), isTrue);

      // 4. Announcements
      controller.createAnnouncement(
        title: 'Storm Shelter Open',
        body: 'Clubhouse Room 2 is open with backup power.',
        category: AnnouncementCategory.safety,
        pin: true,
        scheduledForLabel: 'Tonight, 20:00',
      );
      expect(controller.announcements.first.title, 'Storm Shelter Open');
      expect(controller.announcements.first.isPinned, isTrue);

      // 5. Alerts + receipt confirmation
      controller.broadcastAlert(
        title: 'Power outage on Maple Lane',
        description: 'Crew notified; lanterns available at Clubhouse.',
        severity: AlertSeverity.urgent,
        zoneLabel: 'Maple Lane',
        instructions: 'Use stairwell lighting and conserve phone battery.',
        affectedMemberName: 'Maple Lane Households',
      );
      final alertId = controller.alerts.first.id;
      controller.confirmAlertReceipt(alertId);
      controller.advanceAlertStatus(alertId);
      expect(controller.alerts.first.status, AlertStatus.acknowledged);

      // 6. Messaging + moderation
      final threadId = controller.messageThreads.first.id;
      controller.sendMessage(
        threadId: threadId,
        text: 'Checking on Gate B access now.',
        imageCaption: 'Gate B Clear Photo',
      );
      final msg = controller.messagesForThread(threadId).last;
      controller.moderateMessage(msg.id, MessageModerationStatus.flagged);
      expect(
        controller.messagesForThread(threadId).last.moderationStatus,
        MessageModerationStatus.flagged,
      );

      // 7. Offline behavior
      controller.syncOfflineCache();
      expect(controller.offlineCache.emergencyContactCount, greaterThan(0));
      expect(controller.offlineCache.announcementCount, greaterThan(0));
      controller.toggleSimulatedOfflineMode();
      expect(controller.offlineCache.isOfflineModeSimulated, isTrue);
    });
  });
}
