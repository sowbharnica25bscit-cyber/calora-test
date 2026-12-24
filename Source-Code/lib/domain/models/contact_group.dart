/// Categories of admin-managed contact and member groups (Phase 12).
enum ContactGroupType { neighbourhood, family, building, volunteer }

extension ContactGroupTypeX on ContactGroupType {
  String get label {
    switch (this) {
      case ContactGroupType.neighbourhood:
        return 'Neighbourhood';
      case ContactGroupType.family:
        return 'Family';
      case ContactGroupType.building:
        return 'Building';
      case ContactGroupType.volunteer:
        return 'Volunteer';
    }
  }
}

/// Organizes community members and emergency contacts into coordinated groups.
class ContactGroup {
  const ContactGroup({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    this.memberIds = const [],
    this.contactIds = const [],
  });

  final String id;
  final String name;
  final ContactGroupType type;
  final String description;
  final List<String> memberIds;
  final List<String> contactIds;

  ContactGroup copyWith({
    String? name,
    ContactGroupType? type,
    String? description,
    List<String>? memberIds,
    List<String>? contactIds,
  }) {
    return ContactGroup(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      memberIds: memberIds ?? this.memberIds,
      contactIds: contactIds ?? this.contactIds,
    );
  }
}
