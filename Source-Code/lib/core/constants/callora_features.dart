import '../../domain/enums/user_role.dart';

/// Structured Phase 2 catalog of Callora's core functional pillars.
class CalloraFeatureSpec {
  const CalloraFeatureSpec({
    required this.id,
    required this.title,
    required this.summary,
    required this.primaryDestination,
    this.requiredPermission,
  });

  final String id;
  final String title;
  final String summary;
  final String primaryDestination;
  final RolePermission? requiredPermission;
}

/// Canonical definition of Callora's seven core capabilities.
abstract final class CalloraFeatures {
  static const List<CalloraFeatureSpec> all = [
    CalloraFeatureSpec(
      id: 'community_management',
      title: 'Community Management',
      summary:
          'Organize local neighborhood blocks, verified invite codes, and mutual-aid readiness.',
      primaryDestination: 'Community',
    ),
    CalloraFeatureSpec(
      id: 'member_profiles',
      title: 'Member Profiles',
      summary:
          'Track household unit identifiers, availability status, and emergency access notes.',
      primaryDestination: 'Profile',
    ),
    CalloraFeatureSpec(
      id: 'emergency_contacts',
      title: 'Emergency Contacts',
      summary:
          'Keep prioritized medical, fire, watch, utility, and family numbers one tap away.',
      primaryDestination: 'Contacts',
    ),
    CalloraFeatureSpec(
      id: 'alerts',
      title: 'Safety Alerts & SOS',
      summary:
          'Broadcast critical, urgent, and advisory alerts with acknowledgment and resolution tracking.',
      primaryDestination: 'Alerts',
    ),
    CalloraFeatureSpec(
      id: 'announcements',
      title: 'Community Announcements',
      summary:
          'Share pinned bulletins, utility outages, and neighborhood coordination updates.',
      primaryDestination: 'Community',
      requiredPermission: RolePermission.createAnnouncement,
    ),
    CalloraFeatureSpec(
      id: 'location_sharing',
      title: 'Opt-In Location Sharing',
      summary:
          'Control zone-level or exact emergency beacon sharing with time-boxed privacy defaults.',
      primaryDestination: 'Alerts',
    ),
    CalloraFeatureSpec(
      id: 'role_based_access',
      title: 'Role-Based Access',
      summary:
          'Separate Resident, Block Coordinator, Community Admin, and Responder permissions cleanly.',
      primaryDestination: 'Profile',
    ),
  ];
}
