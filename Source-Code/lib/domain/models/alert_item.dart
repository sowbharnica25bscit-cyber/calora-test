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

/// Represents a neighborhood alert or personal SOS escalation.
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

  AlertItem copyWith({
    AlertStatus? status,
    int? responderCount,
    bool? includesExactBeacon,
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
    );
  }
}
