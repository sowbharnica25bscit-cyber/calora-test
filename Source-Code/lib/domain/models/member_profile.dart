import 'package:material_ui/material_ui.dart';

import '../enums/user_role.dart';

/// Current availability state of a community member.
enum AvailabilityStatus { available, onDuty, away, needsCheckIn }

extension AvailabilityStatusX on AvailabilityStatus {
  String get label {
    switch (this) {
      case AvailabilityStatus.available:
        return 'Available';
      case AvailabilityStatus.onDuty:
        return 'On Duty';
      case AvailabilityStatus.away:
        return 'Away';
      case AvailabilityStatus.needsCheckIn:
        return 'Needs Check-In';
    }
  }
}

/// Live incident safety-check status (Phase 18).
enum SafetyCheckStatus { safe, needAssistance, unavailable }

extension SafetyCheckStatusX on SafetyCheckStatus {
  String get label {
    switch (this) {
      case SafetyCheckStatus.safe:
        return 'Safe';
      case SafetyCheckStatus.needAssistance:
        return 'Need Assistance';
      case SafetyCheckStatus.unavailable:
        return 'Unavailable';
    }
  }
}

/// Built-in avatar style presets so members can customize their photograph
/// offline without external network dependencies.
enum ProfilePhotoPreset {
  tealShield(label: 'Shield Teal', colorValue: 0xFF0F766E, icon: Icons.person_rounded),
  amberBeacon(label: 'Amber Watch', colorValue: 0xFFB45309, icon: Icons.volunteer_activism_rounded),
  cobaltResponder(label: 'Responder Blue', colorValue: 0xFF0369A1, icon: Icons.health_and_safety_rounded),
  emeraldNeighbor(label: 'Emerald Aid', colorValue: 0xFF15803D, icon: Icons.home_rounded);

  const ProfilePhotoPreset({
    required this.label,
    required this.colorValue,
    required this.icon,
  });

  final String label;
  final int colorValue;
  final IconData icon;
}

/// Controls which group tier may view a specific piece of member profile data.
enum VisibilityScope {
  community,
  coordinatorsAndFamily,
  familyOnly,
  privateOnly,
}

extension VisibilityScopeX on VisibilityScope {
  String get label {
    switch (this) {
      case VisibilityScope.community:
        return 'Community';
      case VisibilityScope.coordinatorsAndFamily:
        return 'Coordinators & Family';
      case VisibilityScope.familyOnly:
        return 'Family Only';
      case VisibilityScope.privateOnly:
        return 'Only Me';
    }
  }
}

/// Privacy preferences controlling phone, address, location, medical details,
/// notification permissions, and family/community visibility.
class MemberPrivacySettings {
  const MemberPrivacySettings({
    this.sharePhoneWithNeighbors = true,
    this.shareAddressWithNeighbors = true,
    this.medicalNotesRespondersOnly = true,
    this.shareLiveLocation = true,
    this.phoneVisibility = VisibilityScope.community,
    this.addressVisibility = VisibilityScope.coordinatorsAndFamily,
    this.locationVisibility = VisibilityScope.coordinatorsAndFamily,
    this.medicalVisibility = VisibilityScope.coordinatorsAndFamily,
    this.familyVisibilityEnabled = true,
    this.communityVisibilityEnabled = true,
    this.allowEmergencyNotifications = true,
    this.allowGroupNotifications = true,
    this.allowAnnouncementNotifications = true,
  });

  final bool sharePhoneWithNeighbors;
  final bool shareAddressWithNeighbors;
  final bool medicalNotesRespondersOnly;
  final bool shareLiveLocation;

  final VisibilityScope phoneVisibility;
  final VisibilityScope addressVisibility;
  final VisibilityScope locationVisibility;
  final VisibilityScope medicalVisibility;
  final bool familyVisibilityEnabled;
  final bool communityVisibilityEnabled;
  final bool allowEmergencyNotifications;
  final bool allowGroupNotifications;
  final bool allowAnnouncementNotifications;

  MemberPrivacySettings copyWith({
    bool? sharePhoneWithNeighbors,
    bool? shareAddressWithNeighbors,
    bool? medicalNotesRespondersOnly,
    bool? shareLiveLocation,
    VisibilityScope? phoneVisibility,
    VisibilityScope? addressVisibility,
    VisibilityScope? locationVisibility,
    VisibilityScope? medicalVisibility,
    bool? familyVisibilityEnabled,
    bool? communityVisibilityEnabled,
    bool? allowEmergencyNotifications,
    bool? allowGroupNotifications,
    bool? allowAnnouncementNotifications,
  }) {
    return MemberPrivacySettings(
      sharePhoneWithNeighbors:
          sharePhoneWithNeighbors ?? this.sharePhoneWithNeighbors,
      shareAddressWithNeighbors:
          shareAddressWithNeighbors ?? this.shareAddressWithNeighbors,
      medicalNotesRespondersOnly:
          medicalNotesRespondersOnly ?? this.medicalNotesRespondersOnly,
      shareLiveLocation: shareLiveLocation ?? this.shareLiveLocation,
      phoneVisibility: phoneVisibility ?? this.phoneVisibility,
      addressVisibility: addressVisibility ?? this.addressVisibility,
      locationVisibility: locationVisibility ?? this.locationVisibility,
      medicalVisibility: medicalVisibility ?? this.medicalVisibility,
      familyVisibilityEnabled:
          familyVisibilityEnabled ?? this.familyVisibilityEnabled,
      communityVisibilityEnabled:
          communityVisibilityEnabled ?? this.communityVisibilityEnabled,
      allowEmergencyNotifications:
          allowEmergencyNotifications ?? this.allowEmergencyNotifications,
      allowGroupNotifications:
          allowGroupNotifications ?? this.allowGroupNotifications,
      allowAnnouncementNotifications:
          allowAnnouncementNotifications ?? this.allowAnnouncementNotifications,
    );
  }
}

/// Community member profile including photograph, contact, neighborhood address,
/// emergency relationship, medical notes, safety-check status, role, and privacy settings.
class MemberProfile {
  const MemberProfile({
    required this.id,
    required this.fullName,
    required this.addressOrNeighborhood,
    required this.phone,
    required this.role,
    required this.availability,
    required this.isVerified,
    required this.emergencyRelationship,
    required this.medicalNotes,
    required this.locationShareEnabled,
    this.email = '',
    this.photoUrl = '',
    this.photoPreset = ProfilePhotoPreset.tealShield,
    this.privacy = const MemberPrivacySettings(),
    this.safetyStatus = SafetyCheckStatus.safe,
    this.lastSafetyCheckLabel = 'Checked in 12m ago',
  });

  final String id;
  final String fullName;
  final String addressOrNeighborhood;
  final String phone;
  final UserRole role;
  final AvailabilityStatus availability;
  final bool isVerified;
  final String emergencyRelationship;
  final String medicalNotes;
  final bool locationShareEnabled;
  final String email;
  final String photoUrl;
  final ProfilePhotoPreset photoPreset;
  final MemberPrivacySettings privacy;
  final SafetyCheckStatus safetyStatus;
  final String lastSafetyCheckLabel;

  String get unitLabel => addressOrNeighborhood;
  String get medicalOrAccessNote => medicalNotes;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'C';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  MemberProfile copyWith({
    String? fullName,
    String? addressOrNeighborhood,
    String? phone,
    UserRole? role,
    AvailabilityStatus? availability,
    bool? isVerified,
    String? emergencyRelationship,
    String? medicalNotes,
    bool? locationShareEnabled,
    String? email,
    String? photoUrl,
    ProfilePhotoPreset? photoPreset,
    MemberPrivacySettings? privacy,
    SafetyCheckStatus? safetyStatus,
    String? lastSafetyCheckLabel,
  }) {
    return MemberProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      addressOrNeighborhood:
          addressOrNeighborhood ?? this.addressOrNeighborhood,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      availability: availability ?? this.availability,
      isVerified: isVerified ?? this.isVerified,
      emergencyRelationship:
          emergencyRelationship ?? this.emergencyRelationship,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      locationShareEnabled: locationShareEnabled ?? this.locationShareEnabled,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPreset: photoPreset ?? this.photoPreset,
      privacy: privacy ?? this.privacy,
      safetyStatus: safetyStatus ?? this.safetyStatus,
      lastSafetyCheckLabel: lastSafetyCheckLabel ?? this.lastSafetyCheckLabel,
    );
  }
}
