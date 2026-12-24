/// Roles supported by Callora's local community coordination model.
enum UserRole {
  resident,
  blockCoordinator,
  communityAdmin,
  emergencyResponder,
}

/// Fine-grained capabilities controlled by [UserRole].
enum RolePermission {
  createAnnouncement,
  pinAnnouncement,
  broadcastCriticalAlert,
  resolveAlerts,
  manageMembers,
  verifyContacts,
  viewExactLocationBeacons,
}

/// Role metadata and capability matrix for Callora RBAC.
extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.resident:
        return 'Resident';
      case UserRole.blockCoordinator:
        return 'Block Coordinator';
      case UserRole.communityAdmin:
        return 'Community Admin';
      case UserRole.emergencyResponder:
        return 'Emergency Responder';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.resident:
        return 'Resident';
      case UserRole.blockCoordinator:
        return 'Coordinator';
      case UserRole.communityAdmin:
        return 'Admin';
      case UserRole.emergencyResponder:
        return 'Responder';
    }
  }

  String get description {
    switch (this) {
      case UserRole.resident:
        return 'View alerts, manage personal emergency contacts, share opt-in location, and trigger personal SOS.';
      case UserRole.blockCoordinator:
        return 'Coordinate a neighborhood block, verify local contacts, post bulletins, and acknowledge alerts.';
      case UserRole.communityAdmin:
        return 'Manage members and roles, pin official notices, and govern neighborhood coordination settings.';
      case UserRole.emergencyResponder:
        return 'Broadcast critical safety alerts, inspect exact SOS beacons, and resolve active incidents.';
    }
  }

  Set<RolePermission> get permissions {
    switch (this) {
      case UserRole.resident:
        return const {};
      case UserRole.blockCoordinator:
        return const {
          RolePermission.createAnnouncement,
          RolePermission.broadcastCriticalAlert,
          RolePermission.resolveAlerts,
          RolePermission.verifyContacts,
          RolePermission.viewExactLocationBeacons,
        };
      case UserRole.communityAdmin:
        return const {
          RolePermission.createAnnouncement,
          RolePermission.pinAnnouncement,
          RolePermission.broadcastCriticalAlert,
          RolePermission.resolveAlerts,
          RolePermission.manageMembers,
          RolePermission.verifyContacts,
          RolePermission.viewExactLocationBeacons,
        };
      case UserRole.emergencyResponder:
        return const {
          RolePermission.createAnnouncement,
          RolePermission.broadcastCriticalAlert,
          RolePermission.resolveAlerts,
          RolePermission.viewExactLocationBeacons,
        };
    }
  }

  bool hasPermission(RolePermission permission) =>
      permissions.contains(permission);
}

extension RolePermissionX on RolePermission {
  String get label {
    switch (this) {
      case RolePermission.createAnnouncement:
        return 'Create community announcements';
      case RolePermission.pinAnnouncement:
        return 'Pin priority notices';
      case RolePermission.broadcastCriticalAlert:
        return 'Broadcast community critical alerts';
      case RolePermission.resolveAlerts:
        return 'Acknowledge and resolve alerts';
      case RolePermission.manageMembers:
        return 'Manage member roles & roster';
      case RolePermission.verifyContacts:
        return 'Verify emergency contacts';
      case RolePermission.viewExactLocationBeacons:
        return 'View exact SOS location beacons';
    }
  }
}
