/// Categories for verified community and personal emergency contacts.
enum ContactCategory { medical, fireRescue, neighborhoodWatch, family, utility }

extension ContactCategoryX on ContactCategory {
  String get label {
    switch (this) {
      case ContactCategory.medical:
        return 'Medical';
      case ContactCategory.fireRescue:
        return 'Fire & Rescue';
      case ContactCategory.neighborhoodWatch:
        return 'Watch';
      case ContactCategory.family:
        return 'Family';
      case ContactCategory.utility:
        return 'Utility';
    }
  }
}

/// An emergency contact record reachable from Callora Contacts & Quick SOS.
class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.roleOrService,
    required this.phone,
    required this.category,
    required this.isPrimary,
    required this.isVerified,
    required this.responseWindowLabel,
    this.priority = 3,
    this.assignedMemberIds = const [],
    this.isAvailableOffline = true,
    this.smsTemplate =
        'CALLORA ALERT: Requesting urgent assistance in our neighborhood zone.',
    this.notes = '',
  });

  final String id;
  final String name;
  final String roleOrService;
  final String phone;
  final ContactCategory category;
  final bool isPrimary;
  final bool isVerified;
  final String responseWindowLabel;

  /// Lower values appear higher in the directory (1 = highest priority).
  final int priority;

  /// Member IDs assigned to coordinate or respond via this contact.
  final List<String> assignedMemberIds;

  /// Indicates whether this contact is cached locally for offline use.
  final bool isAvailableOffline;

  /// Prefilled SMS message template for one-tap emergency texting.
  final String smsTemplate;
  final String notes;

  EmergencyContact copyWith({
    String? name,
    String? roleOrService,
    String? phone,
    ContactCategory? category,
    bool? isPrimary,
    bool? isVerified,
    String? responseWindowLabel,
    int? priority,
    List<String>? assignedMemberIds,
    bool? isAvailableOffline,
    String? smsTemplate,
    String? notes,
  }) {
    return EmergencyContact(
      id: id,
      name: name ?? this.name,
      roleOrService: roleOrService ?? this.roleOrService,
      phone: phone ?? this.phone,
      category: category ?? this.category,
      isPrimary: isPrimary ?? this.isPrimary,
      isVerified: isVerified ?? this.isVerified,
      responseWindowLabel: responseWindowLabel ?? this.responseWindowLabel,
      priority: priority ?? this.priority,
      assignedMemberIds: assignedMemberIds ?? this.assignedMemberIds,
      isAvailableOffline: isAvailableOffline ?? this.isAvailableOffline,
      smsTemplate: smsTemplate ?? this.smsTemplate,
      notes: notes ?? this.notes,
    );
  }
}
