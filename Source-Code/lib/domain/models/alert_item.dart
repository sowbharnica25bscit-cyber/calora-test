import '../enums/user_role.dart';

/// Urgency tiers for Callora safety and coordination alerts.
enum AlertSeverity { critical, urgent, advisory }

/// Lifecycle state for community safety alerts.
enum AlertStatus { active, acknowledged, resolved }

extension AlertSeverityX on AlertSeverity {
  String get label {
    switch (this) {
      case AlertSeverity.critical:
        return 'Critical SOS';
      case AlertSeverity.urgent:
        return 'Urgent';
      case AlertSeverity.advisory:
        return 'Advisory';
    }
  }
}

extension AlertStatusX on AlertStatus {
  String get label {
    switch (this) {
      case AlertStatus.active:
        return 'Active';
      case AlertStatus.acknowledged:
        return 'Acknowledged';
      case AlertStatus.resolved:
        return 'Resolved';
    }
  }
}

/// Represents a neighborhood alert or personal SOS escalation with action
/// instructions, affected member info, and confirmation tracking (Phase 14).
class AlertItem {
  const AlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.status,
    required this.zoneLabel,
    required this.authorName,
    required this.authorRole,
    required this.createdAtLabel,
    required this.responderCount,
    required this.includesExactBeacon,
    this.instructions = 'Stay clear of the affected zone and await coordinator check-in.',
    this.affectedMemberName = 'All Sector Residents',
    this.confirmedByNames = const [],
  });

  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;
  final AlertStatus status;
  final String zoneLabel;
  final String authorName;
  final UserRole authorRole;
  final String createdAtLabel;
  final int responderCount;
  final bool includesExactBeacon;
  final String instructions;
  final String affectedMemberName;
  final List<String> confirmedByNames;

  bool isConfirmedBy(String memberName) => confirmedByNames.contains(memberName);

  AlertItem copyWith({
    AlertStatus? status,
    int? responderCount,
    bool? includesExactBeacon,
    String? instructions,
    String? affectedMemberName,
    List<String>? confirmedByNames,
  }) {
    return AlertItem(
      id: id,
      title: title,
      description: description,
      severity: severity,
      status: status ?? this.status,
      zoneLabel: zoneLabel,
      authorName: authorName,
      authorRole: authorRole,
      createdAtLabel: createdAtLabel,
      responderCount: responderCount ?? this.responderCount,
      includesExactBeacon: includesExactBeacon ?? this.includesExactBeacon,
      instructions: instructions ?? this.instructions,
      affectedMemberName: affectedMemberName ?? this.affectedMemberName,
      confirmedByNames: confirmedByNames ?? this.confirmedByNames,
    );
  }
}
