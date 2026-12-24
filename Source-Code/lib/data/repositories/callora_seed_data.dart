import '../../domain/enums/user_role.dart';
import '../../domain/models/alert_item.dart';
import '../../domain/models/announcement.dart';
import '../../domain/models/community.dart';
import '../../domain/models/contact_group.dart';
import '../../domain/models/emergency_contact.dart';
import '../../domain/models/location_share.dart';
import '../../domain/models/map_location.dart';
import '../../domain/models/member_profile.dart';
import '../../domain/models/message_item.dart';
import '../../domain/models/moderation_record.dart';
import '../../domain/models/offline_cache_snapshot.dart';
import '../../domain/models/push_notification_item.dart';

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
      priority: 1,
      assignedMemberIds: ['mem-002', 'mem-003'],
      isAvailableOffline: true,
      smsTemplate: 'EMERGENCY: Assistance needed at Sector 4 Oakridge Hub.',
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
      priority: 2,
      assignedMemberIds: ['mem-003', 'mem-004'],
      isAvailableOffline: true,
      smsTemplate: 'MEDICAL TRIAGE: Requesting Sector 4 north gate entry.',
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
      priority: 3,
      assignedMemberIds: ['mem-001', 'mem-002'],
      isAvailableOffline: true,
      smsTemplate: 'WATCH CHECK: Requesting quick patrol near Maple Court.',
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
      priority: 4,
      assignedMemberIds: ['mem-001'],
      isAvailableOffline: true,
      smsTemplate: 'I am checking in via Callora. Will update shortly.',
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
      priority: 5,
      assignedMemberIds: ['mem-002'],
      isAvailableOffline: true,
      smsTemplate: 'UTILITY HAZARD: Reporting outage near pole #OAK-19.',
      notes: 'Provide transformer pole #OAK-19',
    ),
  ];

  static const List<ContactGroup> contactGroups = [
    ContactGroup(
      id: 'grp-001',
      name: 'Sector 4 Neighbourhood Watch',
      type: ContactGroupType.neighbourhood,
      description: 'Primary block coordination tree covering Oakridge & Maple Lane.',
      memberIds: ['mem-001', 'mem-002', 'mem-004'],
      contactIds: ['ec-001', 'ec-003'],
    ),
    ContactGroup(
      id: 'grp-002',
      name: 'Menon Household ICE',
      type: ContactGroupType.family,
      description: 'Personal family members notified immediately on SOS.',
      memberIds: ['mem-001'],
      contactIds: ['ec-004'],
    ),
    ContactGroup(
      id: 'grp-003',
      name: 'Maple Court Building A-C',
      type: ContactGroupType.building,
      description: 'Residents and utility contacts for Maple Court buildings.',
      memberIds: ['mem-001', 'mem-004', 'mem-005'],
      contactIds: ['ec-005'],
    ),
    ContactGroup(
      id: 'grp-004',
      name: 'First-Aid & AED Volunteers',
      type: ContactGroupType.volunteer,
      description: 'Certified local responders ready for medical wellness checks.',
      memberIds: ['mem-002', 'mem-003'],
      contactIds: ['ec-002'],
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
      instructions:
          'Avoid parking near Gate B. Use Cedar Walk pedestrian exit until crew clears the lane.',
      affectedMemberName: 'Maple Court East Residents',
      confirmedByNames: ['Elena Vance', 'Marcus Chen'],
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
      instructions:
          'Save unsaved computer work before 18:00. Report any corridor lighting failure to Watch Desk.',
      affectedMemberName: 'Blocks A–C Households',
      confirmedByNames: ['Elena Vance'],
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
      instructions:
          'All clear. Continue routine evening check-in if grid flickers again.',
      affectedMemberName: 'Priya Nair',
      confirmedByNames: ['Aarav Menon', 'Priya Nair', 'Marcus Chen'],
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
      imageCaption: 'North Gate EMS Lockbox Reference Map',
      isRead: false,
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
      scheduledForLabel: 'Tomorrow, 10:00',
      isRead: true,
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
      imageCaption: 'Courtyard AED Drill Assembly Point',
      scheduledForLabel: 'Sat, 10:00 AM',
      isRead: false,
    ),
  ];

  static const List<PushNotificationItem> notifications = [
    PushNotificationItem(
      id: 'nt-001',
      title: 'Urgent Alert: Fallen tree at Gate B',
      body: 'Marcus Chen reported an obstruction blocking Maple Court East access.',
      category: NotificationCategory.emergencyAlert,
      timestampLabel: '8m ago',
      isRead: false,
      targetRoute: '/alerts',
    ),
    PushNotificationItem(
      id: 'nt-002',
      title: 'New Announcement: North Gate Keypad Protocol',
      body: 'Elena Vance pinned an updated EMS access notice.',
      category: NotificationCategory.announcement,
      timestampLabel: '1h ago',
      isRead: false,
      targetRoute: '/community',
    ),
    PushNotificationItem(
      id: 'nt-003',
      title: 'Group Message: First-Aid Volunteers',
      body: 'Radio check on Channel 3 completed by Station 7 liaison.',
      category: NotificationCategory.groupMessage,
      timestampLabel: '2h ago',
      isRead: false,
      targetRoute: '/contacts',
    ),
    PushNotificationItem(
      id: 'nt-004',
      title: 'Community Invitation: Cedar Creek Safety Network',
      body: 'Invite code CED-118 shared by Sector 2 coordinator.',
      category: NotificationCategory.invitation,
      timestampLabel: 'Yesterday',
      isRead: true,
      targetRoute: '/community-onboarding',
    ),
    PushNotificationItem(
      id: 'nt-005',
      title: 'Account Activity: New Sign-In Verified',
      body: 'Your Callora session was verified for Oakridge Mutual Aid.',
      category: NotificationCategory.accountActivity,
      timestampLabel: 'Yesterday',
      isRead: true,
      targetRoute: '/profile',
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

  // Phase 16: Community messaging seed threads & messages
  static const List<MessageThread> messageThreads = [
    MessageThread(
      id: 'thr-001',
      title: 'Sector 4 Coordination Group',
      type: MessageChannelType.group,
      participantNames: ['Aarav Menon', 'Elena Vance', 'Marcus Chen', 'Priya Nair'],
    ),
    MessageThread(
      id: 'thr-002',
      title: 'Elena Vance (Admin)',
      type: MessageChannelType.privateDirect,
      participantNames: ['Aarav Menon', 'Elena Vance'],
    ),
    MessageThread(
      id: 'thr-003',
      title: 'First-Aid & AED Volunteers',
      type: MessageChannelType.group,
      participantNames: ['Aarav Menon', 'Marcus Chen', 'Elena Vance'],
    ),
  ];

  static const List<ChatMessage> messages = [
    ChatMessage(
      id: 'msg-001',
      threadId: 'thr-001',
      senderName: 'Marcus Chen',
      text: 'East lane at Gate B is blocked. Keep emergency access clear via Cedar Walk.',
      timestampLabel: '10:12 AM',
      isRead: true,
      imageCaption: 'Gate B Obstruction Photo',
    ),
    ChatMessage(
      id: 'msg-002',
      threadId: 'thr-001',
      senderName: 'Aarav Menon',
      text: 'Acknowledged. Posting a pinned route update for Maple Court residents.',
      timestampLabel: '10:14 AM',
      isRead: true,
      isFromCurrentUser: true,
    ),
    ChatMessage(
      id: 'msg-003',
      threadId: 'thr-002',
      senderName: 'Elena Vance',
      text: 'Please verify the spare radio batteries in Lobby Locker 2 before 18:00.',
      timestampLabel: '09:45 AM',
      isRead: true,
    ),
    ChatMessage(
      id: 'msg-004',
      threadId: 'thr-003',
      senderName: 'Marcus Chen',
      text: 'Station 7 AED refresher drill starts Saturday at 10:00 AM sharp.',
      timestampLabel: 'Yesterday',
      isRead: false,
    ),
  ];

  // Phase 17: Community boundary & map pins
  static const CommunityBoundary defaultBoundary = CommunityBoundary(
    communityName: 'Oakridge Mutual Aid',
    sectorCode: 'SECTOR-4',
    radiusLabel: '1.2 km coverage zone',
    northLandmark: 'North Gate • Oakridge Blvd',
    southLandmark: 'South Creek • Cedar Walk',
  );

  static const List<MapLocationPin> mapPins = [
    MapLocationPin(
      id: 'pin-001',
      title: 'Oakridge Courtyard Assembly',
      type: MapLocationType.meetingPoint,
      description: 'Primary headcount and radio check-in point for Blocks A–C.',
      x: 0.48,
      y: 0.34,
      zoneLabel: 'Central Courtyard',
      capacityLabel: '120 people',
    ),
    MapLocationPin(
      id: 'pin-002',
      title: 'Clubhouse Storm Shelter',
      type: MapLocationType.shelter,
      description: 'Backup generator, drinking water drums, and charging hub.',
      x: 0.25,
      y: 0.52,
      zoneLabel: 'West Wing • Room 2',
      capacityLabel: '80 people',
    ),
    MapLocationPin(
      id: 'pin-003',
      title: 'St. Jude Clinic Triage Zone',
      type: MapLocationType.safeLocation,
      description: '24/7 verified medical safe location with ambulance bay.',
      x: 0.72,
      y: 0.28,
      zoneLabel: 'North-East Corner',
      capacityLabel: 'Open 24h',
    ),
    MapLocationPin(
      id: 'pin-004',
      title: 'Fallen Tree — Gate B',
      type: MapLocationType.incident,
      description: 'Roadway obstructed. Emergency vehicles reroute via Cedar Walk.',
      x: 0.68,
      y: 0.69,
      zoneLabel: 'Maple Court East',
      capacityLabel: 'Urgent',
    ),
  ];

  // Phase 19: Admin & moderator seed data
  static const List<CommunityInvitation> invitations = [
    CommunityInvitation(
      id: 'inv-001',
      code: 'OAK-402',
      label: 'Primary Sector 4 Resident Link',
      usesLabel: '42 / 100 used',
      isActive: true,
    ),
    CommunityInvitation(
      id: 'inv-002',
      code: 'VOL-910',
      label: 'First-Aid Volunteer Onboarding',
      usesLabel: '6 / 20 used',
      isActive: true,
    ),
  ];

  static const List<ModerationWarning> warnings = [
    ModerationWarning(
      id: 'warn-001',
      targetMemberName: 'David Okafor',
      reason: 'Posted unverified outage rumor in group chat.',
      issuedByName: 'Elena Vance',
      timestampLabel: '2 days ago',
    ),
  ];

  static const List<SafetyReport> reports = [
    SafetyReport(
      id: 'rep-001',
      subject: 'Unverified road-closure claim',
      reportedByName: 'Priya Nair',
      details: 'Message in Sector 4 Group claimed North Gate is locked permanently.',
      timestampLabel: '1h ago',
      status: ReportStatus.open,
    ),
    SafetyReport(
      id: 'rep-002',
      subject: 'Dim stairwell lighting in Block C',
      reportedByName: 'Aarav Menon',
      details: 'Second-floor emergency light flickers during test checks.',
      timestampLabel: 'Yesterday',
      status: ReportStatus.reviewing,
    ),
  ];

  // Phase 20: Offline cache snapshot
  static const OfflineCacheSnapshot defaultOfflineSnapshot =
      OfflineCacheSnapshot(
    lastSyncedLabel: 'Just now (local snapshot)',
    emergencyContactCount: 5,
    announcementCount: 3,
    incidentInstructionCount: 3,
    communityName: 'Oakridge Mutual Aid',
    estimatedSizeKb: 248,
    isOfflineModeSimulated: false,
  );
}
