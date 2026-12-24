import '../../domain/enums/user_role.dart';
import '../../domain/models/alert_item.dart';
import '../../domain/models/announcement.dart';
import '../../domain/models/community.dart';
import '../../domain/models/emergency_contact.dart';
import '../../domain/models/location_share.dart';
import '../../domain/models/member_profile.dart';

/// Offline-first initial dataset for Callora community coordination.
abstract final class CalloraSeedData {
  static const Community defaultCommunity = Community(
    id: 'comm-oakridge-01',
    name: 'Oakridge Mutual Aid',
    zoneLabel: 'Sector 4 • Oakridge & Maple Lane',
    inviteCode: 'OAK-402',
    memberCount: 148,
    activeCoordinatorCount: 6,
    isVerified: true,
    description:
        'Resident-led emergency readiness, outage updates, and block watch coordination for Oakridge.',
  );

  static const MemberProfile defaultCurrentUser = MemberProfile(
    id: 'mem-001',
    fullName: 'Aarav Menon',
    unitLabel: 'Maple Court • Unit 4B',
    phone: '+1 (555) 234-8910',
    role: UserRole.blockCoordinator,
    availability: AvailabilityStatus.available,
    isVerified: true,
    medicalOrAccessNote: 'Gate PIN #4021 • Ground-floor first-aid kit available',
    locationShareEnabled: true,
  );

  static const List<MemberProfile> members = [
    defaultCurrentUser,
    MemberProfile(
      id: 'mem-002',
      fullName: 'Elena Vance',
      unitLabel: 'Oakridge North • Unit 1A',
      phone: '+1 (555) 391-4420',
      role: UserRole.communityAdmin,
      availability: AvailabilityStatus.onDuty,
      isVerified: true,
      medicalOrAccessNote: 'Master AED holder • Lobby supply locker key',
      locationShareEnabled: true,
    ),
    MemberProfile(
      id: 'mem-003',
      fullName: 'Marcus Chen',
      unitLabel: 'Station 7 Liaison',
      phone: '+1 (555) 802-1190',
      role: UserRole.emergencyResponder,
      availability: AvailabilityStatus.onDuty,
      isVerified: true,
      medicalOrAccessNote: 'EMT-B certified • Portable radio Ch. 3',
      locationShareEnabled: true,
    ),
    MemberProfile(
      id: 'mem-004',
      fullName: 'Priya Nair',
      unitLabel: 'Cedar Walk • Unit 2C',
      phone: '+1 (555) 640-7712',
      role: UserRole.resident,
      availability: AvailabilityStatus.available,
      isVerified: true,
      medicalOrAccessNote: 'Senior parent in residence — elevator assistance preferred',
      locationShareEnabled: false,
    ),
    MemberProfile(
      id: 'mem-005',
      fullName: 'David Okafor',
      unitLabel: 'Maple Court • Unit 6A',
      phone: '+1 (555) 719-0034',
      role: UserRole.resident,
      availability: AvailabilityStatus.away,
      isVerified: false,
      medicalOrAccessNote: 'Away until Sunday evening',
      locationShareEnabled: false,
    ),
  ];

  static const List<EmergencyContact> emergencyContacts = [
    EmergencyContact(
      id: 'ec-001',
      name: 'Regional Emergency Dispatch',
      roleOrService: 'Police • Fire • Ambulance',
      phone: '911',
      category: ContactCategory.fireRescue,
      isPrimary: true,
      isVerified: true,
      responseWindowLabel: 'Immediate 24/7',
      notes: 'Primary municipal emergency line',
    ),
    EmergencyContact(
      id: 'ec-002',
      name: 'St. Jude Urgent Medical Desk',
      roleOrService: '24h Triage & Ambulance Dispatch',
      phone: '+1 (555) 900-4411',
      category: ContactCategory.medical,
      isPrimary: true,
      isVerified: true,
      responseWindowLabel: 'Avg 6 min dispatch',
      notes: 'Ask for Sector 4 north gate entry',
    ),
    EmergencyContact(
      id: 'ec-003',
      name: 'Oakridge Night Watch Desk',
      roleOrService: 'Verified Block Patrol Coordinator',
      phone: '+1 (555) 412-8890',
      category: ContactCategory.neighborhoodWatch,
      isPrimary: true,
      isVerified: true,
      responseWindowLabel: 'Under 3 min local',
      notes: 'Staffed 19:00–07:00 daily',
    ),
    EmergencyContact(
      id: 'ec-004',
      name: 'Meera Menon (Family)',
      roleOrService: 'Primary Household ICE Contact',
      phone: '+1 (555) 288-1045',
      category: ContactCategory.family,
      isPrimary: true,
      isVerified: true,
      responseWindowLabel: 'Personal ICE',
      notes: 'Auto-notified on Critical SOS',
    ),
    EmergencyContact(
      id: 'ec-005',
      name: 'Metro Grid Outage & Gas',
      roleOrService: 'Downed Lines & Gas Leak Line',
      phone: '+1 (555) 777-3100',
      category: ContactCategory.utility,
      isPrimary: false,
      isVerified: true,
      responseWindowLabel: '24/7 Utility Crew',
      notes: 'Provide transformer pole #OAK-19',
    ),
  ];

  static const List<AlertItem> alerts = [
    AlertItem(
      id: 'al-001',
      title: 'Fallen tree blocking Maple Court East access',
      description:
          'East lane is obstructed near Gate B. Emergency vehicles should route via Cedar Walk.',
      severity: AlertSeverity.urgent,
      status: AlertStatus.active,
      zoneLabel: 'Maple Court • Gate B',
      authorName: 'Marcus Chen',
      authorRole: UserRole.emergencyResponder,
      createdAtLabel: '8m ago',
      responderCount: 3,
      includesExactBeacon: true,
    ),
    AlertItem(
      id: 'al-002',
      title: 'Planned backup generator test (Block A-C)',
      description:
          'Brief 2-minute transfer check scheduled at 18:00. Elevator doors remain unlocked.',
      severity: AlertSeverity.advisory,
      status: AlertStatus.acknowledged,
      zoneLabel: 'Sector 4 • Blocks A-C',
      authorName: 'Elena Vance',
      authorRole: UserRole.communityAdmin,
      createdAtLabel: '42m ago',
      responderCount: 2,
      includesExactBeacon: false,
    ),
    AlertItem(
      id: 'al-003',
      title: 'Wellness check completed for Unit 2C',
      description:
          'Power restoration confirmed and backup oxygen supply verified by block coordinator.',
      severity: AlertSeverity.critical,
      status: AlertStatus.resolved,
      zoneLabel: 'Cedar Walk • Unit 2C',
      authorName: 'Aarav Menon',
      authorRole: UserRole.blockCoordinator,
      createdAtLabel: '3h ago',
      responderCount: 4,
      includesExactBeacon: true,
    ),
  ];

  static const List<Announcement> announcements = [
    Announcement(
      id: 'an-001',
      title: 'Updated North Gate Emergency Keypad Protocol',
      body:
          'Fire & EMS access codes have been synchronized with Station 7. Residents should keep emergency contacts marked primary.',
      category: AnnouncementCategory.safety,
      authorName: 'Elena Vance',
      authorRole: UserRole.communityAdmin,
      publishedLabel: 'Today, 09:30',
      isPinned: true,
    ),
    Announcement(
      id: 'an-002',
      title: 'Water pressure maintenance on Maple Lane',
      body:
          'Scheduled valve replacement tomorrow from 10:00–12:00. Drinking water reserves are stocked at Clubhouse Room 2.',
      category: AnnouncementCategory.maintenance,
      authorName: 'Aarav Menon',
      authorRole: UserRole.blockCoordinator,
      publishedLabel: 'Yesterday',
      isPinned: false,
    ),
    Announcement(
      id: 'an-003',
      title: 'Saturday First-Aid & AED Refresher Drill',
      body:
          'Hands-on 45-minute community CPR and radio check-in practice at Oakridge Courtyard, 10:00 AM.',
      category: AnnouncementCategory.event,
      authorName: 'Marcus Chen',
      authorRole: UserRole.emergencyResponder,
      publishedLabel: '2 days ago',
      isPinned: false,
    ),
  ];

  static const LocationShare defaultLocationShare = LocationShare(
    isActive: true,
    precision: LocationPrecision.approximateZone,
    zoneLabel: 'Maple Court • Sector 4',
    expiresInLabel: 'Active for 4h',
    emergencyOverrideEnabled: true,
    activeWatchersCount: 3,
  );
}
