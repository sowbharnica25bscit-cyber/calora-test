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

/// Central offline-first state controller for Callora authentication, onboarding,
/// theme/accessibility settings, and community coordination data.
class AppSessionController extends ChangeNotifier {
  AppSessionController({
    bool initialAuthenticated = false,
    bool initialOnboardingComplete = false,
    ThemeMode initialThemeMode = ThemeMode.system,
    this.splashResolveDelay = const Duration(milliseconds: 1400),
    this.startupResolver,
  })  : _isAuthenticated = initialAuthenticated,
        _hasCompletedOnboarding = initialOnboardingComplete,
        _themeMode = initialThemeMode;

  bool _isAuthenticated;
  bool _hasCompletedOnboarding;
  ThemeMode _themeMode;
  final Duration splashResolveDelay;
  final Future<String> Function(AppSessionController controller)?
      startupResolver;

  bool _highContrast = false;
  bool _largeTouchTargets = false;
  bool _largeTextMode = false;
  bool _reduceMotion = false;

  Community _activeCommunity = CalloraSeedData.defaultCommunity;
  MemberProfile _currentUser = CalloraSeedData.defaultCurrentUser;
  List<MemberProfile> _members = List.of(CalloraSeedData.members);
  List<EmergencyContact> _contacts =
      List.of(CalloraSeedData.emergencyContacts);
  List<AlertItem> _alerts = List.of(CalloraSeedData.alerts);
  List<Announcement> _announcements = List.of(CalloraSeedData.announcements);
  LocationShare _locationShare = CalloraSeedData.defaultLocationShare;

  bool get isAuthenticated => _isAuthenticated;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  ThemeMode get themeMode => _themeMode;
  bool get highContrast => _highContrast;
  bool get largeTouchTargets => _largeTouchTargets;
  bool get largeTextMode => _largeTextMode;
  bool get reduceMotion => _reduceMotion;

  Community get activeCommunity => _activeCommunity;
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

  /// Resolves the initial post-splash route based on auth and onboarding status.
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
    return AppRoutes.dashboard;
  }

  void signIn({
    required String fullName,
    required String communityCode,
    required UserRole role,
    bool skipOnboarding = false,
  }) {
    final trimmedName = fullName.trim();
    final trimmedCode = communityCode.trim().toUpperCase();

    _currentUser = _currentUser.copyWith(
      fullName: trimmedName.isEmpty ? _currentUser.fullName : trimmedName,
      role: role,
    );
    _members = [
      _currentUser,
      ..._members.where((m) => m.id != _currentUser.id),
    ];

    if (trimmedCode.isNotEmpty) {
      _activeCommunity = _activeCommunity.copyWith(inviteCode: trimmedCode);
    }

    _isAuthenticated = true;
    if (skipOnboarding) {
      _hasCompletedOnboarding = true;
    }
    notifyListeners();
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void resetOnboarding() {
    _hasCompletedOnboarding = false;
    notifyListeners();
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
    _members = _members
        .map((m) => m.id == _currentUser.id ? _currentUser : m)
        .toList();
    notifyListeners();
  }

  void updateAvailability(AvailabilityStatus status) {
    _currentUser = _currentUser.copyWith(availability: status);
    _members = _members
        .map((m) => m.id == _currentUser.id ? _currentUser : m)
        .toList();
    notifyListeners();
  }

  void toggleLocationSharing() {
    final nextActive = !_locationShare.isActive;
    _locationShare = _locationShare.copyWith(isActive: nextActive);
    _currentUser = _currentUser.copyWith(locationShareEnabled: nextActive);
    _members = _members
        .map((m) => m.id == _currentUser.id ? _currentUser : m)
        .toList();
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
