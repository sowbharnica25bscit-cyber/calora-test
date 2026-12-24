/// Issued warning recorded by community admins or moderators (Phase 19).
class ModerationWarning {
  const ModerationWarning({
    required this.id,
    required this.targetMemberName,
    required this.reason,
    required this.issuedByName,
    required this.timestampLabel,
  });

  final String id;
  final String targetMemberName;
  final String reason;
  final String issuedByName;
  final String timestampLabel;
}

/// Status lifecycle for member safety/content reports.
enum ReportStatus { open, reviewing, resolved }

extension ReportStatusX on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.open:
        return 'Open';
      case ReportStatus.reviewing:
        return 'Reviewing';
      case ReportStatus.resolved:
        return 'Resolved';
    }
  }
}

/// Report filed by members for moderator review.
class SafetyReport {
  const SafetyReport({
    required this.id,
    required this.subject,
    required this.reportedByName,
    required this.details,
    required this.timestampLabel,
    this.status = ReportStatus.open,
  });

  final String id;
  final String subject;
  final String reportedByName;
  final String details;
  final String timestampLabel;
  final ReportStatus status;

  SafetyReport copyWith({ReportStatus? status}) {
    return SafetyReport(
      id: id,
      subject: subject,
      reportedByName: reportedByName,
      details: details,
      timestampLabel: timestampLabel,
      status: status ?? this.status,
    );
  }
}

/// Invite link/code entry managed by admins.
class CommunityInvitation {
  const CommunityInvitation({
    required this.id,
    required this.code,
    required this.label,
    required this.usesLabel,
    this.isActive = true,
  });

  final String id;
  final String code;
  final String label;
  final String usesLabel;
  final bool isActive;

  CommunityInvitation copyWith({bool? isActive}) {
    return CommunityInvitation(
      id: id,
      code: code,
      label: label,
      usesLabel: usesLabel,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Governance settings controlled by Community Admins (Phase 19).
class CommunityGovernanceSettings {
  const CommunityGovernanceSettings({
    this.coordinatorsCanPostAnnouncements = true,
    this.respondersCanPostAnnouncements = true,
    this.residentsCanPostAnnouncements = false,
    this.requireApprovalForNewMembers = true,
    this.strictMessageModeration = true,
  });

  final bool coordinatorsCanPostAnnouncements;
  final bool respondersCanPostAnnouncements;
  final bool residentsCanPostAnnouncements;
  final bool requireApprovalForNewMembers;
  final bool strictMessageModeration;

  CommunityGovernanceSettings copyWith({
    bool? coordinatorsCanPostAnnouncements,
    bool? respondersCanPostAnnouncements,
    bool? residentsCanPostAnnouncements,
    bool? requireApprovalForNewMembers,
    bool? strictMessageModeration,
  }) {
    return CommunityGovernanceSettings(
      coordinatorsCanPostAnnouncements: coordinatorsCanPostAnnouncements ??
          this.coordinatorsCanPostAnnouncements,
      respondersCanPostAnnouncements:
          respondersCanPostAnnouncements ?? this.respondersCanPostAnnouncements,
      residentsCanPostAnnouncements:
          residentsCanPostAnnouncements ?? this.residentsCanPostAnnouncements,
      requireApprovalForNewMembers:
          requireApprovalForNewMembers ?? this.requireApprovalForNewMembers,
      strictMessageModeration:
          strictMessageModeration ?? this.strictMessageModeration,
    );
  }
}
