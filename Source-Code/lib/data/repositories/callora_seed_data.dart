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

  static const List<Community> availableCommunities = [
    defaultCommunity,
    Community(
      id: 'comm-cedar-02',
      name: 'Cedar Creek Safety Network',
      zoneLabel: 'Sector 2 • Cedar Creek & Pine Ave',
      inviteCode: 'CED-118',
      memberCount: 94,
      activeCoordinatorCount: 4,
      isVerified: true,
      description:
          'Flood-watch updates, senior wellness check-ins, and certified medical responders.',
    ),
    Community(
      id: 'comm-harbor-03',
      name: 'Harborview Resilience Hub',
      zoneLabel: 'Sector 7 • Harborview District',
      inviteCode: 'HAR-705',
      memberCount: 215,
      activeCoordinatorCount: 9,
      isVerified: true,
      description:
          'Coastal storm shelter coordination, power-outage backup hubs, and family check-ins.',
    ),
    Community(
      id: 'comm-maple-04',
      name: 'Maple Terrace Watch',
      zoneLabel: 'Sector 1 • Maple Terrace East',
      inviteCode: 'MAP-309',
      memberCount: 62,
      activeCoordinatorCount: 3,
      isVerified: false,
      description:
          'Neighborhood block watch, utility outage reporting, and pet-safe emergency support.',
    ),
  ];

  static const MemberProfile defaultCurrentUser = MemberProfile(
    id: 'mem-001',
    fullName: 'Aarav Menon',
    email: 'aarav.menon@oakridge.org',
    addressOrNeighborhood: 'Maple Court • Unit 4B, Sector 4',
    phone: '+1 (555) 234-8910',
    role: UserRole.blockCoordinator,
    availability: AvailabilityStatus.available,
    isVerified: true,
    emergencyRelationship: 'Spouse — Meera Menon (+1 555-288-1045)',
    medicalNotes:
        'No known allergies • Ground-floor first-aid kit • Gate PIN #4021',
    locationShareEnabled: true,
    photoPreset: ProfilePhotoPreset.tealShield,
    privacy: MemberPrivacySettings(
      sharePhoneWithNeighbors: true,
      shareAddressWithNeighbors: true,
      medicalNotesRespondersOnly: true,
      shareLiveLocation: true,
    ),
  );

  static const List<MemberProfile> members = [
    defaultCurrentUser,
    MemberProfile(
      id: 'mem-002',
      fullName: 'Elena Vance',
      email: 'elena.vance@oakridge.org',
      addressOrNeighborhood: 'Oakridge North • Unit 1A',
      phone: '+1 (555) 391-4420',
      role: UserRole.communityAdmin,
      availability: AvailabilityStatus.onDuty,
      isVerified: true,
      emergencyRelationship: 'Partner — Liam Vance (+1 555-402-9901)',
      medicalNotes: 'Master AED holder • Lobby supply locker key',
      locationShareEnabled: true,
      photoPreset: ProfilePhotoPreset.amberBeacon,
    ),
    MemberProfile(
      id: 'mem-003',
      fullName: 'Marcus Chen',
      email: 'marcus.chen@station7.org',
      addressOrNeighborhood: 'Station 7 Liaison • Sector 4',
      phone: '+1 (555) 802-1190',
      role: UserRole.emergencyResponder,
      availability: AvailabilityStatus.onDuty,
      isVerified: true,
      emergencyRelationship: 'Dispatch Lead — Station 7 (+1 555-800-0007)',
      medicalNotes: 'EMT-B certified • Portable radio Ch. 3',
      locationShareEnabled: true,
      photoPreset: ProfilePhotoPreset.cobaltResponder,
    ),
    MemberProfile(
      id: 'mem-004',
      fullName: 'Priya Nair',
      email: 'priya.nair@oakridge.org',
      addressOrNeighborhood: 'Cedar Walk • Unit 2C',
      phone: '+1 (555) 640-7712',
      role: UserRole.resident,
      availability: AvailabilityStatus.available,
      isVerified: true,
      emergencyRelationship: 'Daughter — Ananya Nair (+1 555-640-1180)',
      medicalNotes: 'Senior parent in residence — elevator assistance preferred',
      locationShareEnabled: false,
      photoPreset: ProfilePhotoPreset.emeraldNeighbor,
    ),
    MemberProfile(
      id: 'mem-005',
      fullName: 'David Okafor',
      email: 'david.okafor@oakridge.org',
      addressOrNeighborhood: 'Maple Court • Unit 6A',
      phone: '+1 (555) 719-0034',
      role: UserRole.resident,
      availability: AvailabilityStatus.away,
      isVerified: false,
      emergencyRelationship: 'Brother — Samuel Okafor (+1 555-719-9920)',
      medicalNotes: 'Away until Sunday evening • Asthma inhaler in Unit 6A',
      locationShareEnabled: false,
      photoPreset: ProfilePhotoPreset.tealShield,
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
