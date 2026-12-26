import 'package:material_ui/material_ui.dart';

import '../core/l10n/callora_localizations.dart';
import '../core/navigation/app_routes.dart';
import '../core/services/callora_error_and_analytics.dart';
import '../data/repositories/callora_seed_data.dart';
import '../domain/enums/user_role.dart';
import '../domain/models/alert_item.dart';
import '../domain/models/announcement.dart';
import '../domain/models/community.dart';
import '../domain/models/contact_group.dart';
import '../domain/models/emergency_contact.dart';
import '../domain/models/location_share.dart';
import '../domain/models/map_location.dart';
import '../domain/models/member_profile.dart';
import '../domain/models/message_item.dart';
import '../domain/models/moderation_record.dart';
import '../domain/models/offline_cache_snapshot.dart';
import '../domain/models/push_notification_item.dart';

/// Auth result returned by async sign-in and recovery workflows.
class AuthOperationResult {
  const AuthOperationResult.success([this.message]) : isSuccess = true;
  const AuthOperationResult.failure(this.message) : isSuccess = false;

  final bool isSuccess;
  final String? message;
}

/// Central offline-first state controller for Callora authentication, onboarding,
/// community onboarding, member profile editing, emergency contacts/groups,
/// announcements, alerts, push notifications, and accessibility settings.
class AppSessionController extends ChangeNotifier {
  AppSessionController({
    bool initialAuthenticated = false,
    bool initialOnboardingComplete = false,
    bool? initialCommunityJoined,
    ThemeMode initialThemeMode = ThemeMode.system,
    CalloraLanguage initialLanguage = CalloraLanguage.english,
    CalloraAnalyticsService? analyticsService,
    this.splashResolveDelay = const Duration(milliseconds: 1400),
    this.authOperationDelay = const Duration(milliseconds: 300),
    this.startupResolver,
  })  : _isAuthenticated = initialAuthenticated,
        _hasCompletedOnboarding = initialOnboardingComplete,
        _hasJoinedCommunity =
            initialCommunityJoined ?? initialOnboardingComplete,
        _themeMode = initialThemeMode,
        _language = initialLanguage,
        analytics = analyticsService ?? CalloraAnalyticsService();

  final CalloraAnalyticsService analytics;
  bool _isAuthenticated;
  bool _hasCompletedOnboarding;
  bool _hasJoinedCommunity;
  ThemeMode _themeMode;
  CalloraLanguage _language;
  final Duration splashResolveDelay;
  final Duration authOperationDelay;
  final Future<String> Function(AppSessionController controller)?
      startupResolver;

  bool _highContrast = false;
  bool _largeTouchTargets = false;
  bool _largeTextMode = false;
  bool _reduceMotion = false;

  String _authProviderLabel = 'Email';
  Community _activeCommunity = CalloraSeedData.defaultCommunity;
  List<Community> _knownCommunities =
      List.of(CalloraSeedData.availableCommunities);
  MemberProfile _currentUser = CalloraSeedData.defaultCurrentUser;
  List<MemberProfile> _members = List.of(CalloraSeedData.members);
  List<EmergencyContact> _contacts =
      List.of(CalloraSeedData.emergencyContacts);
  List<ContactGroup> _contactGroups = List.of(CalloraSeedData.contactGroups);
  List<AlertItem> _alerts = List.of(CalloraSeedData.alerts);
  List<Announcement> _announcements = List.of(CalloraSeedData.announcements);
  List<PushNotificationItem> _notifications =
      List.of(CalloraSeedData.notifications);
  PushNotificationPreferences _notificationPreferences =
      const PushNotificationPreferences();
  final List<MessageThread> _threads = List.of(CalloraSeedData.messageThreads);
  List<ChatMessage> _messages = List.of(CalloraSeedData.messages);
  final CommunityBoundary _boundary = CalloraSeedData.defaultBoundary;
  List<MapLocationPin> _mapPins = List.of(CalloraSeedData.mapPins);
  List<CommunityInvitation> _invitations =
      List.of(CalloraSeedData.invitations);
  List<ModerationWarning> _warnings = List.of(CalloraSeedData.warnings);
  List<SafetyReport> _reports = List.of(CalloraSeedData.reports);
  CommunityGovernanceSettings _governance =
      const CommunityGovernanceSettings();
  OfflineCacheSnapshot _offlineCache = CalloraSeedData.defaultOfflineSnapshot;
  LocationShare _locationShare = CalloraSeedData.defaultLocationShare;

  bool get isAuthenticated => _isAuthenticated;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get hasJoinedCommunity => _hasJoinedCommunity;
  String get authProviderLabel => _authProviderLabel;
  ThemeMode get themeMode => _themeMode;
  CalloraLanguage get language => _language;
  CalloraStrings get strings => CalloraStrings.of(_language);
  bool get highContrast => _highContrast;
  bool get largeTouchTargets => _largeTouchTargets;
  bool get largeTextMode => _largeTextMode;
  bool get reduceMotion => _reduceMotion;

  Community get activeCommunity => _activeCommunity;
  List<Community> get knownCommunities => List.unmodifiable(_knownCommunities);
  MemberProfile get currentUser => _currentUser;
  UserRole get currentRole => _currentUser.role;
  List<MemberProfile> get members => List.unmodifiable(_members);
  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);
  List<ContactGroup> get contactGroups => List.unmodifiable(_contactGroups);
  List<AlertItem> get alerts => List.unmodifiable(_alerts);
  List<Announcement> get announcements => List.unmodifiable(_announcements);
  List<PushNotificationItem> get notifications =>
      List.unmodifiable(_notifications);
  PushNotificationPreferences get notificationPreferences =>
      _notificationPreferences;
  List<MessageThread> get messageThreads => List.unmodifiable(_threads);
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  CommunityBoundary get communityBoundary => _boundary;
  List<MapLocationPin> get mapPins => List.unmodifiable(_mapPins);
  List<CommunityInvitation> get invitations => List.unmodifiable(_invitations);
  List<ModerationWarning> get warnings => List.unmodifiable(_warnings);
  List<SafetyReport> get reports => List.unmodifiable(_reports);
  CommunityGovernanceSettings get governance => _governance;
  OfflineCacheSnapshot get offlineCache => _offlineCache;
  LocationShare get locationShare => _locationShare;

  bool get canModerate =>
      hasPermission(RolePermission.manageMembers) ||
      hasPermission(RolePermission.resolveAlerts);

  bool get canCurrentRolePostAnnouncement {
    switch (_currentUser.role) {
      case UserRole.communityAdmin:
        return true;
      case UserRole.blockCoordinator:
        return _governance.coordinatorsCanPostAnnouncements;
      case UserRole.emergencyResponder:
        return _governance.respondersCanPostAnnouncements;
      case UserRole.resident:
        return _governance.residentsCanPostAnnouncements;
    }
  }

  int get activeAlertCount =>
      _alerts.where((a) => a.status != AlertStatus.resolved).length;

  int get unreadAnnouncementCount =>
      _announcements.where((a) => !a.isRead).length;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  int get offlineContactCount =>
      _contacts.where((c) => c.isAvailableOffline).length;

  bool hasPermission(RolePermission permission) =>
      _currentUser.role.hasPermission(permission);

  /// Resolves the initial post-splash route based on auth, onboarding, and community status.
  Future<String> resolveStartupRoute() async {
    if (startupResolver != null) {
      return startupResolver!(this);
    }
    if (splashResolveDelay > Duration.zero) {
      await Future<void>.delayed(splashResolveDelay);
    }
    return nextRequiredRoute;
  }

  String get nextRequiredRoute {
    if (!_isAuthenticated) return AppRoutes.auth;
    if (!_hasCompletedOnboarding) return AppRoutes.onboarding;
    if (!_hasJoinedCommunity) return AppRoutes.communityOnboarding;
    return AppRoutes.dashboard;
  }

  Future<void> _simulateAuthLatency() async {
    if (authOperationDelay > Duration.zero) {
      await Future<void>.delayed(authOperationDelay);
    }
  }

  /// Phase 7: Email & password authentication or account registration.
  Future<AuthOperationResult> signInWithEmail({
    required String email,
    required String password,
    String fullName = '',
    bool isSignUp = false,
    UserRole role = UserRole.blockCoordinator,
  }) async {
    await _simulateAuthLatency();

    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@') || !normalizedEmail.contains('.')) {
      return const AuthOperationResult.failure(
        'Enter a valid email address.',
      );
    }
    if (password.trim().length < 6) {
      return const AuthOperationResult.failure(
        'Password must be at least 6 characters.',
      );
    }
    if (password.trim() == 'wrongpass' || password.trim() == 'invalid') {
      return const AuthOperationResult.failure(
        'Incorrect email or password. Try again or use password recovery.',
      );
    }

    _authProviderLabel = isSignUp ? 'Email Registration' : 'Email';
    final resolvedName = fullName.trim().isNotEmpty
        ? fullName.trim()
        : _deriveNameFromEmail(normalizedEmail);

    _applySignedInUser(
      fullName: resolvedName,
      email: normalizedEmail,
      role: role,
    );
    return const AuthOperationResult.success();
  }

  /// Phase 7: Password recovery request for email accounts.
  Future<AuthOperationResult> requestPasswordReset({
    required String email,
  }) async {
    await _simulateAuthLatency();

    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      return const AuthOperationResult.failure(
        'Please enter a valid account email for recovery.',
      );
    }
    if (normalized.endsWith('@unknown.invalid')) {
      return const AuthOperationResult.failure(
        'No Callora account found for that email address.',
      );
    }

    return AuthOperationResult.success(
      'Recovery link sent to $normalized. Check your inbox.',
    );
  }

  /// Phase 7: Phone OTP dispatch.
  Future<AuthOperationResult> sendPhoneOtp({required String phone}) async {
    await _simulateAuthLatency();
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      return const AuthOperationResult.failure(
        'Enter a valid phone number with at least 10 digits.',
      );
    }
    return AuthOperationResult.success(
      '6-digit verification code sent to ${phone.trim()}.',
    );
  }

  /// Phase 7: Phone OTP verification and sign-in.
  Future<AuthOperationResult> verifyPhoneOtp({
    required String phone,
    required String otpCode,
    UserRole role = UserRole.blockCoordinator,
  }) async {
    await _simulateAuthLatency();
    final trimmedOtp = otpCode.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(trimmedOtp)) {
      return const AuthOperationResult.failure(
        'Verification code must be 6 digits.',
      );
    }
    if (trimmedOtp == '000000') {
      return const AuthOperationResult.failure(
        'Invalid or expired verification code. Request a new OTP.',
      );
    }

    _authProviderLabel = 'Phone OTP';
    _applySignedInUser(
      phone: phone.trim(),
      role: role,
    );
    return const AuthOperationResult.success();
  }

  /// Phase 7: Google Sign-In flow with simulated cancellation/network handling.
  Future<AuthOperationResult> signInWithGoogle({
    required String googleAccountEmail,
    String displayName = 'Aarav Menon',
    UserRole role = UserRole.blockCoordinator,
    bool simulateFailure = false,
  }) async {
    await _simulateAuthLatency();
    if (simulateFailure) {
      return const AuthOperationResult.failure(
        'Google Sign-In could not complete. Check connection and try again.',
      );
    }

    _authProviderLabel = 'Google';
    _applySignedInUser(
      fullName: displayName.trim(),
      email: googleAccountEmail.trim(),
      role: role,
    );
    return const AuthOperationResult.success();
  }

  void _applySignedInUser({
    String? fullName,
    String? email,
    String? phone,
    required UserRole role,
  }) {
    _currentUser = _currentUser.copyWith(
      fullName: (fullName != null && fullName.isNotEmpty)
          ? fullName
          : _currentUser.fullName,
      email: (email != null && email.isNotEmpty) ? email : _currentUser.email,
      phone: (phone != null && phone.isNotEmpty) ? phone : _currentUser.phone,
      role: role,
    );
    _syncCurrentUserInMembers();
    _isAuthenticated = true;
    _pushNotificationInternal(
      title: 'Account Activity: Signed in via $_authProviderLabel',
      body: 'Session activated for ${_currentUser.fullName}.',
      category: NotificationCategory.accountActivity,
      targetRoute: AppRoutes.profile,
    );
    notifyListeners();
  }

  void _syncCurrentUserInMembers() {
    _members = [
      _currentUser,
      ..._members.where((m) => m.id != _currentUser.id),
    ];
  }

  String _deriveNameFromEmail(String email) {
    final prefix = email.split('@').first;
    final words = prefix
        .split(RegExp(r'[._-]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .toList();
    return words.isEmpty ? _currentUser.fullName : words.join(' ');
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void resetOnboarding() {
    _hasCompletedOnboarding = false;
    notifyListeners();
  }

  /// Phase 8: Extract and join a community from an invite code or invitation URL.
  AuthOperationResult joinCommunityByCodeOrLink(String rawInput) {
    final extracted = extractInviteCode(rawInput);
    if (extracted.isEmpty) {
      return const AuthOperationResult.failure(
        'Enter an invite code (e.g. OAK-402) or valid Callora invite link.',
      );
    }

    final match = _knownCommunities.where(
      (c) => c.inviteCode.toUpperCase() == extracted,
    );
    if (match.isEmpty) {
      return AuthOperationResult.failure(
        'No community found for "$extracted". Check the code or search nearby hubs.',
      );
    }

    joinCommunity(match.first);
    return AuthOperationResult.success('Joined ${match.first.name}.');
  }

  /// Parses codes from raw strings or URLs like `https://callora.app/join/OAK-402`.
  static String extractInviteCode(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return '';
    final uri = Uri.tryParse(trimmed);
    if (uri != null && (uri.hasScheme || trimmed.contains('/join/'))) {
      final nonEmptySegments =
          uri.pathSegments.where((s) => s.trim().isNotEmpty).toList();
      if (nonEmptySegments.isNotEmpty) {
        return nonEmptySegments.last.trim().toUpperCase();
      }
      final queryCode = uri.queryParameters['code'];
      if (queryCode != null && queryCode.trim().isNotEmpty) {
        return queryCode.trim().toUpperCase();
      }
    }
    return trimmed.toUpperCase();
  }

  /// Phase 8: Join a selected community from search or code lookup.
  void joinCommunity(Community community) {
    final alreadyTracked = _knownCommunities.any((c) => c.id == community.id);
    if (!alreadyTracked) {
      _knownCommunities = [community, ..._knownCommunities];
    }
    _activeCommunity = community.copyWith(
      memberCount: community.memberCount + 1,
    );
    _knownCommunities = _knownCommunities
        .map((c) => c.id == community.id ? _activeCommunity : c)
        .toList();
    _locationShare = _locationShare.copyWith(zoneLabel: community.zoneLabel);
    _hasJoinedCommunity = true;
    _pushNotificationInternal(
      title: 'Invitation Accepted: ${community.name}',
      body: 'Connected to ${community.zoneLabel} (${community.inviteCode}).',
      category: NotificationCategory.invitation,
      targetRoute: AppRoutes.dashboard,
    );
    notifyListeners();
  }

  /// Phase 8: Create a new neighborhood community and become its Community Admin.
  Community createCommunity({
    required String name,
    required String zoneLabel,
    required String description,
    String inviteCode = '',
  }) {
    final cleanName = name.trim();
    final prefix = cleanName
        .replaceAll(RegExp(r'[^A-Za-z]'), '')
        .toUpperCase()
        .padRight(3, 'X')
        .substring(0, 3);
    final code = inviteCode.trim().isEmpty
        ? '$prefix-${100 + (_knownCommunities.length * 107) % 899}'
        : inviteCode.trim().toUpperCase();

    final created = Community(
      id: 'comm-${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      zoneLabel: zoneLabel.trim(),
      inviteCode: code,
      memberCount: 1,
      activeCoordinatorCount: 1,
      isVerified: true,
      description: description.trim(),
    );

    _knownCommunities = [created, ..._knownCommunities];
    _activeCommunity = created;
    _currentUser = _currentUser.copyWith(role: UserRole.communityAdmin);
    _syncCurrentUserInMembers();
    _locationShare = _locationShare.copyWith(zoneLabel: created.zoneLabel);
    _hasJoinedCommunity = true;
    notifyListeners();
    return created;
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    analytics.logEvent('theme_changed', category: 'ui', summary: mode.name);
    notifyListeners();
  }

  void setLanguage(CalloraLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    analytics.logEvent(
      'language_changed',
      category: 'i18n',
      summary: '${lang.code} (${lang.isRtl ? "RTL" : "LTR"})',
    );
    notifyListeners();
  }

  void setHighContrast(bool enabled) {
    _highContrast = enabled;
    notifyListeners();
  }

  void setLargeTouchTargets(bool enabled) {
    _largeTouchTargets = enabled;
    notifyListeners();
  }

  void setLargeTextMode(bool enabled) {
    _largeTextMode = enabled;
    notifyListeners();
  }

  void setReduceMotion(bool enabled) {
    _reduceMotion = enabled;
    notifyListeners();
  }

  void switchRole(UserRole role) {
    _currentUser = _currentUser.copyWith(role: role);
    _syncCurrentUserInMembers();
    notifyListeners();
  }

  void updateAvailability(AvailabilityStatus status) {
    _currentUser = _currentUser.copyWith(availability: status);
    _syncCurrentUserInMembers();
    notifyListeners();
  }

  /// Phase 9: Save editable member profile details.
  void updateCurrentUserProfile({
    required String fullName,
    required String phone,
    required String addressOrNeighborhood,
    required String emergencyRelationship,
    required String medicalNotes,
    String? photoUrl,
    ProfilePhotoPreset? photoPreset,
  }) {
    _currentUser = _currentUser.copyWith(
      fullName: fullName.trim(),
      phone: phone.trim(),
      addressOrNeighborhood: addressOrNeighborhood.trim(),
      emergencyRelationship: emergencyRelationship.trim(),
      medicalNotes: medicalNotes.trim(),
      photoUrl: photoUrl?.trim(),
      photoPreset: photoPreset,
    );
    _syncCurrentUserInMembers();
    _pushNotificationInternal(
      title: 'Account Activity: Profile Updated',
      body: 'Emergency details updated for ${_currentUser.fullName}.',
      category: NotificationCategory.accountActivity,
      targetRoute: AppRoutes.profile,
    );
    notifyListeners();
  }

  /// Phase 9 & Privacy: Update granular member profile privacy preferences.
  void updatePrivacySettings(MemberPrivacySettings privacy) {
    _currentUser = _currentUser.copyWith(
      privacy: privacy,
      locationShareEnabled: privacy.shareLiveLocation,
    );
    _locationShare = _locationShare.copyWith(
      isActive: privacy.shareLiveLocation,
    );
    _notificationPreferences = _notificationPreferences.copyWith(
      emergencyAlerts: privacy.allowEmergencyNotifications,
      groupMessages: privacy.allowGroupNotifications,
      announcements: privacy.allowAnnouncementNotifications,
    );
    _syncCurrentUserInMembers();
    analytics.logEvent('privacy_updated', category: 'privacy');
    notifyListeners();
  }

  void toggleLocationSharing() {
    final nextActive = !_locationShare.isActive;
    _locationShare = _locationShare.copyWith(isActive: nextActive);
    _currentUser = _currentUser.copyWith(
      locationShareEnabled: nextActive,
      privacy: _currentUser.privacy.copyWith(shareLiveLocation: nextActive),
    );
    _syncCurrentUserInMembers();
    notifyListeners();
  }

  void setLocationPrecision(LocationPrecision precision) {
    _locationShare = _locationShare.copyWith(precision: precision);
    notifyListeners();
  }

  void toggleEmergencyOverride() {
    _locationShare = _locationShare.copyWith(
      emergencyOverrideEnabled: !_locationShare.emergencyOverrideEnabled,
    );
    notifyListeners();
  }

  /// Phase 11: Add emergency contact with priority, member assignment, and offline flag.
  void addEmergencyContact({
    required String name,
    required String roleOrService,
    required String phone,
    required ContactCategory category,
    bool isPrimary = false,
    int? priority,
    List<String> assignedMemberIds = const [],
    bool isAvailableOffline = true,
    String smsTemplate =
        'CALLORA ALERT: Requesting urgent assistance in our neighborhood zone.',
  }) {
    final nextPriority = priority ?? (_contacts.length + 1);
    final contact = EmergencyContact(
      id: 'ec-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      roleOrService: roleOrService.trim(),
      phone: phone.trim(),
      category: category,
      isPrimary: isPrimary,
      isVerified: hasPermission(RolePermission.verifyContacts),
      responseWindowLabel: isPrimary ? 'Priority ICE' : 'Community Contact',
      priority: nextPriority,
      assignedMemberIds: assignedMemberIds.isEmpty
          ? [_currentUser.id]
          : assignedMemberIds,
      isAvailableOffline: isAvailableOffline,
      smsTemplate: smsTemplate.trim(),
    );
    _contacts = [contact, ..._contacts];
    _normalizeContactPriorities();
    notifyListeners();
  }

  void togglePrimaryContact(String id) {
    _contacts = _contacts
        .map((c) => c.id == id ? c.copyWith(isPrimary: !c.isPrimary) : c)
        .toList();
    notifyListeners();
  }

  /// Phase 11: Reorder contact priority up (-1) or down (+1).
  void moveContactPriority(String id, int delta) {
    final sorted = [..._contacts]
      ..sort((a, b) => a.priority.compareTo(b.priority));
    final idx = sorted.indexWhere((c) => c.id == id);
    if (idx < 0) return;
    final targetIdx = (idx + delta).clamp(0, sorted.length - 1);
    if (targetIdx == idx) return;

    final moved = sorted.removeAt(idx);
    sorted.insert(targetIdx, moved);
    _contacts = [
      for (var i = 0; i < sorted.length; i++)
        sorted[i].copyWith(priority: i + 1),
    ];
    notifyListeners();
  }

  void _normalizeContactPriorities() {
    final sorted = [..._contacts]
      ..sort((a, b) => a.priority.compareTo(b.priority));
    _contacts = [
      for (var i = 0; i < sorted.length; i++)
        sorted[i].copyWith(priority: i + 1),
    ];
  }

  /// Phase 11: Toggle offline cache availability for an emergency contact.
  void toggleContactOfflineAvailability(String id) {
    _contacts = _contacts
        .map(
          (c) => c.id == id
              ? c.copyWith(isAvailableOffline: !c.isAvailableOffline)
              : c,
        )
        .toList();
    notifyListeners();
  }

  /// Phase 11: Assign or unassign a member to coordinate a specific contact.
  void toggleMemberAssignmentForContact(String contactId, String memberId) {
    _contacts = _contacts.map((c) {
      if (c.id != contactId) return c;
      final assigned = [...c.assignedMemberIds];
      if (assigned.contains(memberId)) {
        assigned.remove(memberId);
      } else {
        assigned.add(memberId);
      }
      return c.copyWith(assignedMemberIds: assigned);
    }).toList();
    notifyListeners();
  }

  /// Phase 12: Create a contact group (admin only via manageMembers permission).
  ContactGroup? createContactGroup({
    required String name,
    required ContactGroupType type,
    required String description,
    List<String> memberIds = const [],
    List<String> contactIds = const [],
  }) {
    if (!hasPermission(RolePermission.manageMembers)) return null;
    final group = ContactGroup(
      id: 'grp-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      type: type,
      description: description.trim(),
      memberIds: List.of(memberIds),
      contactIds: List.of(contactIds),
    );
    _contactGroups = [group, ..._contactGroups];
    _pushNotificationInternal(
      title: 'Group Created: ${group.name}',
      body: '${group.type.label} group ready with ${memberIds.length} members.',
      category: NotificationCategory.groupMessage,
      targetRoute: AppRoutes.contacts,
    );
    notifyListeners();
    return group;
  }

  void toggleMemberInGroup(String groupId, String memberId) {
    if (!hasPermission(RolePermission.manageMembers)) return;
    _contactGroups = _contactGroups.map((g) {
      if (g.id != groupId) return g;
      final next = [...g.memberIds];
      if (next.contains(memberId)) {
        next.remove(memberId);
      } else {
        next.add(memberId);
      }
      return g.copyWith(memberIds: next);
    }).toList();
    notifyListeners();
  }

  void toggleContactInGroup(String groupId, String contactId) {
    if (!hasPermission(RolePermission.manageMembers)) return;
    _contactGroups = _contactGroups.map((g) {
      if (g.id != groupId) return g;
      final next = [...g.contactIds];
      if (next.contains(contactId)) {
        next.remove(contactId);
      } else {
        next.add(contactId);
      }
      return g.copyWith(contactIds: next);
    }).toList();
    notifyListeners();
  }

  void deleteContactGroup(String groupId) {
    if (!hasPermission(RolePermission.manageMembers)) return;
    _contactGroups = _contactGroups.where((g) => g.id != groupId).toList();
    notifyListeners();
  }

  /// Phase 14: Broadcast an emergency alert with severity, location, instructions,
  /// affected member, and automatic push notification delivery.
  void broadcastAlert({
    required String title,
    required String description,
    required AlertSeverity severity,
    String? zoneLabel,
    String instructions =
        'Stay clear of the affected area and confirm your safety status.',
    String affectedMemberName = 'All Sector Residents',
    bool includeExactBeacon = false,
  }) {
    final resolvedZone = (zoneLabel != null && zoneLabel.trim().isNotEmpty)
        ? zoneLabel.trim()
        : _locationShare.zoneLabel;
    final item = AlertItem(
      id: 'al-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      severity: severity,
      status: AlertStatus.active,
      zoneLabel: resolvedZone,
      authorName: _currentUser.fullName,
      authorRole: _currentUser.role,
      createdAtLabel: 'Just now',
      responderCount: 1,
      includesExactBeacon:
          includeExactBeacon || severity == AlertSeverity.critical,
      instructions: instructions.trim().isEmpty
          ? 'Await instructions from your Block Coordinator.'
          : instructions.trim(),
      affectedMemberName: affectedMemberName.trim().isEmpty
          ? 'All Sector Residents'
          : affectedMemberName.trim(),
      confirmedByNames: [_currentUser.fullName],
    );
    if (severity == AlertSeverity.critical &&
        _locationShare.emergencyOverrideEnabled) {
      _locationShare = _locationShare.copyWith(
        isActive: true,
        precision: LocationPrecision.exactBeacon,
      );
    }
    _alerts = [item, ..._alerts];
    _pushNotificationInternal(
      title: '${severity.label}: ${item.title}',
      body: '${item.zoneLabel} • Affected: ${item.affectedMemberName}',
      category: NotificationCategory.emergencyAlert,
      targetRoute: AppRoutes.alerts,
    );
    notifyListeners();
  }

  /// Phase 14: Allow any member to confirm receipt / safety for an alert.
  void confirmAlertReceipt(String id) {
    final name = _currentUser.fullName;
    _alerts = _alerts.map((alert) {
      if (alert.id != id) return alert;
      if (alert.confirmedByNames.contains(name)) return alert;
      return alert.copyWith(
        confirmedByNames: [...alert.confirmedByNames, name],
        responderCount: alert.responderCount + 1,
      );
    }).toList();
    notifyListeners();
  }

  void advanceAlertStatus(String id) {
    if (!hasPermission(RolePermission.resolveAlerts)) return;
    _alerts = _alerts.map((alert) {
      if (alert.id != id) return alert;
      final nextStatus = switch (alert.status) {
        AlertStatus.active => AlertStatus.acknowledged,
        AlertStatus.acknowledged => AlertStatus.resolved,
        AlertStatus.resolved => AlertStatus.resolved,
      };
      return alert.copyWith(
        status: nextStatus,
        responderCount: alert.responderCount + 1,
      );
    }).toList();
    notifyListeners();
  }

  /// Phase 13: Create an announcement with optional media, scheduling, and pinning.
  void createAnnouncement({
    required String title,
    required String body,
    required AnnouncementCategory category,
    bool pin = false,
    String imageUrl = '',
    String imageCaption = '',
    String? scheduledForLabel,
  }) {
    if (!hasPermission(RolePermission.createAnnouncement)) return;
    final canPin = hasPermission(RolePermission.pinAnnouncement);
    final schedule = scheduledForLabel?.trim();
    final item = Announcement(
      id: 'an-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      body: body.trim(),
      category: category,
      authorName: _currentUser.fullName,
      authorRole: _currentUser.role,
      publishedLabel: (schedule != null && schedule.isNotEmpty)
          ? 'Scheduled'
          : 'Just now',
      isPinned: pin && canPin,
      imageUrl: imageUrl.trim(),
      imageCaption: imageCaption.trim(),
      scheduledForLabel:
          (schedule != null && schedule.isNotEmpty) ? schedule : null,
      isRead: true,
    );
    _announcements = [item, ..._announcements];
    _pushNotificationInternal(
      title: 'Announcement: ${item.title}',
      body: '${item.authorName} posted in ${item.category.label}.',
      category: NotificationCategory.announcement,
      targetRoute: AppRoutes.community,
    );
    notifyListeners();
  }

  void togglePinAnnouncement(String id) {
    if (!hasPermission(RolePermission.pinAnnouncement)) return;
    _announcements = _announcements
        .map((a) => a.id == id ? a.copyWith(isPinned: !a.isPinned) : a)
        .toList();
    notifyListeners();
  }

  /// Phase 13: Mark a single announcement read/unread.
  void toggleAnnouncementRead(String id) {
    _announcements = _announcements
        .map((a) => a.id == id ? a.copyWith(isRead: !a.isRead) : a)
        .toList();
    notifyListeners();
  }

  void markAllAnnouncementsRead() {
    _announcements =
        _announcements.map((a) => a.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  /// Phase 15: Push notification inbox & preference management.
  void _pushNotificationInternal({
    required String title,
    required String body,
    required NotificationCategory category,
    required String targetRoute,
  }) {
    if (!_notificationPreferences.isEnabled(category)) return;
    final item = PushNotificationItem(
      id: 'nt-${DateTime.now().millisecondsSinceEpoch}-${_notifications.length}',
      title: title,
      body: body,
      category: category,
      timestampLabel: 'Just now',
      isRead: false,
      targetRoute: targetRoute,
    );
    _notifications = [item, ..._notifications];
  }

  void sendSimulatedNotification(NotificationCategory category) {
    final (title, body, route) = switch (category) {
      NotificationCategory.emergencyAlert => (
          'Test Emergency Alert: Sector 4 Drill',
          'Simulated critical push delivered with high-priority banner.',
          AppRoutes.alerts,
        ),
      NotificationCategory.announcement => (
          'New Bulletin: Community Water Reserve Check',
          'Coordinator scheduled a supply check at Clubhouse Room 2.',
          AppRoutes.community,
        ),
      NotificationCategory.groupMessage => (
          'Group Message: Neighbourhood Watch',
          'North gate patrol shift handover confirmed.',
          AppRoutes.contacts,
        ),
      NotificationCategory.invitation => (
          'Community Invitation: Harborview Hub',
          'Use code HAR-705 to join Sector 7 updates.',
          AppRoutes.communityOnboarding,
        ),
      NotificationCategory.accountActivity => (
          'Account Activity: Security Check',
          'Offline contact cache verified on this device.',
          AppRoutes.profile,
        ),
    };
    _pushNotificationInternal(
      title: title,
      body: body,
      category: category,
      targetRoute: route,
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  void updateNotificationPreferences(PushNotificationPreferences prefs) {
    _notificationPreferences = prefs;
    notifyListeners();
  }

  // Phase 16: Community Messaging & Moderation
  List<ChatMessage> messagesForThread(String threadId) {
    return _messages.where((m) => m.threadId == threadId).toList();
  }

  void sendMessage({
    required String threadId,
    required String text,
    String imageUrl = '',
    String imageCaption = '',
  }) {
    final cleanText = text.trim();
    if (cleanText.isEmpty && imageUrl.trim().isEmpty && imageCaption.trim().isEmpty) {
      return;
    }
    final msg = ChatMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      threadId: threadId,
      senderName: _currentUser.fullName,
      text: cleanText,
      timestampLabel: 'Just now',
      imageUrl: imageUrl.trim(),
      imageCaption: imageCaption.trim(),
      isRead: true,
      isFromCurrentUser: true,
    );
    _messages = [..._messages, msg];
    final threadMatches = _threads.where((t) => t.id == threadId);
    final threadTitle =
        threadMatches.isEmpty ? 'Community Chat' : threadMatches.first.title;
    _pushNotificationInternal(
      title: 'Group Message: $threadTitle',
      body: '${_currentUser.fullName}: ${cleanText.isEmpty ? "Sent an image" : cleanText}',
      category: NotificationCategory.groupMessage,
      targetRoute: AppRoutes.messages,
    );
    notifyListeners();
  }

  void markThreadRead(String threadId) {
    _messages = _messages
        .map((m) => m.threadId == threadId ? m.copyWith(isRead: true) : m)
        .toList();
    notifyListeners();
  }

  void moderateMessage(
    String messageId,
    MessageModerationStatus status, {
    String note = '',
  }) {
    if (!canModerate && status == MessageModerationStatus.removed) return;
    _messages = _messages
        .map(
          (m) => m.id == messageId
              ? m.copyWith(
                  moderationStatus: status,
                  moderationNote: note.trim(),
                )
              : m,
        )
        .toList();
    notifyListeners();
  }

  // Phase 17: Community Safety Map Pin Creation
  void addMapPin({
    required String title,
    required MapLocationType type,
    required String description,
    required String zoneLabel,
    double x = 0.5,
    double y = 0.5,
  }) {
    final pin = MapLocationPin(
      id: 'pin-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      type: type,
      description: description.trim(),
      x: x.clamp(0.08, 0.92),
      y: y.clamp(0.1, 0.9),
      zoneLabel: zoneLabel.trim(),
    );
    _mapPins = [pin, ..._mapPins];
    notifyListeners();
  }

  // Phase 18: Live Safety Status Check-In
  void updateSafetyStatus(SafetyCheckStatus status) {
    _currentUser = _currentUser.copyWith(
      safetyStatus: status,
      lastSafetyCheckLabel: 'Updated just now',
    );
    _syncCurrentUserInMembers();
    if (status == SafetyCheckStatus.needAssistance) {
      broadcastAlert(
        title: '${_currentUser.fullName} marked Need Assistance',
        description:
            'Live safety-check escalation from ${_currentUser.addressOrNeighborhood}.',
        severity: AlertSeverity.critical,
        zoneLabel: _currentUser.addressOrNeighborhood,
        affectedMemberName: _currentUser.fullName,
        instructions: 'Nearest Block Coordinator please verify status immediately.',
        includeExactBeacon: true,
      );
      return;
    }
    notifyListeners();
  }

  // Phase 19: Admin & Moderator Tools
  void toggleMemberVerification(String memberId) {
    if (!canModerate) return;
    _members = _members
        .map((m) => m.id == memberId ? m.copyWith(isVerified: !m.isVerified) : m)
        .toList();
    if (_currentUser.id == memberId) {
      _currentUser =
          _currentUser.copyWith(isVerified: !_currentUser.isVerified);
    }
    notifyListeners();
  }

  void createInvitation({required String label, required String code}) {
    if (!canModerate) return;
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty) return;
    final invite = CommunityInvitation(
      id: 'inv-${DateTime.now().millisecondsSinceEpoch}',
      code: cleanCode,
      label: label.trim().isEmpty ? 'Community Invite' : label.trim(),
      usesLabel: '0 / 50 used',
      isActive: true,
    );
    _invitations = [invite, ..._invitations];
    notifyListeners();
  }

  void toggleInvitationActive(String id) {
    if (!canModerate) return;
    _invitations = _invitations
        .map((i) => i.id == id ? i.copyWith(isActive: !i.isActive) : i)
        .toList();
    notifyListeners();
  }

  void issueWarning({
    required String targetMemberName,
    required String reason,
  }) {
    if (!canModerate) return;
    final warning = ModerationWarning(
      id: 'warn-${DateTime.now().millisecondsSinceEpoch}',
      targetMemberName: targetMemberName.trim(),
      reason: reason.trim(),
      issuedByName: _currentUser.fullName,
      timestampLabel: 'Just now',
    );
    _warnings = [warning, ..._warnings];
    notifyListeners();
  }

  void advanceReportStatus(String reportId) {
    if (!canModerate) return;
    _reports = _reports.map((r) {
      if (r.id != reportId) return r;
      final next = switch (r.status) {
        ReportStatus.open => ReportStatus.reviewing,
        ReportStatus.reviewing => ReportStatus.resolved,
        ReportStatus.resolved => ReportStatus.resolved,
      };
      return r.copyWith(status: next);
    }).toList();
    notifyListeners();
  }

  void updateGovernanceSettings(CommunityGovernanceSettings next) {
    if (!hasPermission(RolePermission.manageMembers)) return;
    _governance = next;
    notifyListeners();
  }

  // Phase 20: Offline & Local Storage Cache Sync
  void syncOfflineCache() {
    final offlineContacts = _contacts.where((c) => c.isAvailableOffline).length;
    final instructionCount = _alerts.length;
    final estimatedKb =
        (offlineContacts * 14) + (_announcements.length * 36) + (instructionCount * 18) + 28;
    _offlineCache = _offlineCache.copyWith(
      lastSyncedLabel: 'Synced just now',
      emergencyContactCount: offlineContacts,
      announcementCount: _announcements.length,
      incidentInstructionCount: instructionCount,
      communityName: _activeCommunity.name,
      estimatedSizeKb: estimatedKb,
    );
    notifyListeners();
  }

  void toggleSimulatedOfflineMode() {
    _offlineCache = _offlineCache.copyWith(
      isOfflineModeSimulated: !_offlineCache.isOfflineModeSimulated,
    );
    notifyListeners();
  }

  void clearOfflineCache() {
    _offlineCache = _offlineCache.copyWith(
      lastSyncedLabel: 'Cache cleared',
      emergencyContactCount: 0,
      announcementCount: 0,
      incidentInstructionCount: 0,
      estimatedSizeKb: 0,
    );
    notifyListeners();
  }
}
