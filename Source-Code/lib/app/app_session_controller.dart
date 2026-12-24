import 'package:material_ui/material_ui.dart';

import '../core/navigation/app_routes.dart';
import '../data/repositories/callora_seed_data.dart';
import '../domain/enums/user_role.dart';
import '../domain/models/alert_item.dart';
import '../domain/models/announcement.dart';
import '../domain/models/community.dart';
import '../domain/models/emergency_contact.dart';
import '../domain/models/location_share.dart';
import '../domain/models/member_profile.dart';

/// Auth result returned by async sign-in and recovery workflows.
class AuthOperationResult {
  const AuthOperationResult.success([this.message]) : isSuccess = true;
  const AuthOperationResult.failure(this.message) : isSuccess = false;

  final bool isSuccess;
  final String? message;
}

/// Central offline-first state controller for Callora authentication, onboarding,
/// community onboarding, member profile editing, theme/accessibility settings,
/// and neighborhood coordination data.
class AppSessionController extends ChangeNotifier {
  AppSessionController({
    bool initialAuthenticated = false,
    bool initialOnboardingComplete = false,
    bool? initialCommunityJoined,
    ThemeMode initialThemeMode = ThemeMode.system,
    this.splashResolveDelay = const Duration(milliseconds: 1400),
    this.authOperationDelay = const Duration(milliseconds: 300),
    this.startupResolver,
  })  : _isAuthenticated = initialAuthenticated,
        _hasCompletedOnboarding = initialOnboardingComplete,
        _hasJoinedCommunity =
            initialCommunityJoined ?? initialOnboardingComplete,
        _themeMode = initialThemeMode;

  bool _isAuthenticated;
  bool _hasCompletedOnboarding;
  bool _hasJoinedCommunity;
  ThemeMode _themeMode;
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
  List<AlertItem> _alerts = List.of(CalloraSeedData.alerts);
  List<Announcement> _announcements = List.of(CalloraSeedData.announcements);
  LocationShare _locationShare = CalloraSeedData.defaultLocationShare;

  bool get isAuthenticated => _isAuthenticated;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get hasJoinedCommunity => _hasJoinedCommunity;
  String get authProviderLabel => _authProviderLabel;
  ThemeMode get themeMode => _themeMode;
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
  List<AlertItem> get alerts => List.unmodifiable(_alerts);
  List<Announcement> get announcements => List.unmodifiable(_announcements);
  LocationShare get locationShare => _locationShare;

  int get activeAlertCount =>
      _alerts.where((a) => a.status != AlertStatus.resolved).length;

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
    if (uri != null &&
        (uri.hasScheme || trimmed.contains('/join/'))) {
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
    notifyListeners();
  }

  /// Phase 9: Update granular member profile privacy preferences.
  void updatePrivacySettings(MemberPrivacySettings privacy) {
    _currentUser = _currentUser.copyWith(
      privacy: privacy,
      locationShareEnabled: privacy.shareLiveLocation,
    );
    _locationShare = _locationShare.copyWith(
      isActive: privacy.shareLiveLocation,
    );
    _syncCurrentUserInMembers();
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

  void addEmergencyContact({
    required String name,
    required String roleOrService,
    required String phone,
    required ContactCategory category,
    bool isPrimary = false,
  }) {
    final contact = EmergencyContact(
      id: 'ec-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      roleOrService: roleOrService.trim(),
      phone: phone.trim(),
      category: category,
      isPrimary: isPrimary,
      isVerified: hasPermission(RolePermission.verifyContacts),
      responseWindowLabel: isPrimary ? 'Priority ICE' : 'Community Contact',
    );
    _contacts = [contact, ..._contacts];
    notifyListeners();
  }

  void togglePrimaryContact(String id) {
    _contacts = _contacts
        .map((c) => c.id == id ? c.copyWith(isPrimary: !c.isPrimary) : c)
        .toList();
    notifyListeners();
  }

  void broadcastAlert({
    required String title,
    required String description,
    required AlertSeverity severity,
    bool includeExactBeacon = false,
  }) {
    final item = AlertItem(
      id: 'al-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      severity: severity,
      status: AlertStatus.active,
      zoneLabel: _locationShare.zoneLabel,
      authorName: _currentUser.fullName,
      authorRole: _currentUser.role,
      createdAtLabel: 'Just now',
      responderCount: 1,
      includesExactBeacon:
          includeExactBeacon || severity == AlertSeverity.critical,
    );
    if (severity == AlertSeverity.critical &&
        _locationShare.emergencyOverrideEnabled) {
      _locationShare = _locationShare.copyWith(
        isActive: true,
        precision: LocationPrecision.exactBeacon,
      );
    }
    _alerts = [item, ..._alerts];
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

  void createAnnouncement({
    required String title,
    required String body,
    required AnnouncementCategory category,
    bool pin = false,
  }) {
    if (!hasPermission(RolePermission.createAnnouncement)) return;
    final canPin = hasPermission(RolePermission.pinAnnouncement);
    final item = Announcement(
      id: 'an-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      body: body.trim(),
      category: category,
      authorName: _currentUser.fullName,
      authorRole: _currentUser.role,
      publishedLabel: 'Just now',
      isPinned: pin && canPin,
    );
    _announcements = [item, ..._announcements];
    notifyListeners();
  }

  void togglePinAnnouncement(String id) {
    if (!hasPermission(RolePermission.pinAnnouncement)) return;
    _announcements = _announcements
        .map((a) => a.id == id ? a.copyWith(isPinned: !a.isPinned) : a)
        .toList();
    notifyListeners();
  }
}
