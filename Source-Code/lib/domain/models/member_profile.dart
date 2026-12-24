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

/// Community member profile including contact, unit, role, and readiness info.
class MemberProfile {
  const MemberProfile({
    required this.id,
    required this.fullName,
    required this.unitLabel,
    required this.phone,
    required this.role,
    required this.availability,
    required this.isVerified,
    required this.medicalOrAccessNote,
    required this.locationShareEnabled,
  });

  final String id;
  final String fullName;
  final String unitLabel;
  final String phone;
  final UserRole role;
  final AvailabilityStatus availability;
  final bool isVerified;
  final String medicalOrAccessNote;
  final bool locationShareEnabled;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'C';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  MemberProfile copyWith({
    String? fullName,
    String? unitLabel,
    String? phone,
    UserRole? role,
    AvailabilityStatus? availability,
    bool? isVerified,
    String? medicalOrAccessNote,
    bool? locationShareEnabled,
  }) {
    return MemberProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      unitLabel: unitLabel ?? this.unitLabel,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      availability: availability ?? this.availability,
      isVerified: isVerified ?? this.isVerified,
      medicalOrAccessNote: medicalOrAccessNote ?? this.medicalOrAccessNote,
      locationShareEnabled: locationShareEnabled ?? this.locationShareEnabled,
    );
  }
}
