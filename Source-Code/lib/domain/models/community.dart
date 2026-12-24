/// Represents a local neighborhood or mutual-aid community in Callora.
class Community {
  const Community({
    required this.id,
    required this.name,
    required this.zoneLabel,
    required this.inviteCode,
    required this.memberCount,
    required this.activeCoordinatorCount,
    required this.isVerified,
    required this.description,
  });

  final String id;
  final String name;
  final String zoneLabel;
  final String inviteCode;
  final int memberCount;
  final int activeCoordinatorCount;
  final bool isVerified;
  final String description;

  Community copyWith({
    String? name,
    String? zoneLabel,
    String? inviteCode,
    int? memberCount,
    int? activeCoordinatorCount,
    bool? isVerified,
    String? description,
  }) {
    return Community(
      id: id,
      name: name ?? this.name,
      zoneLabel: zoneLabel ?? this.zoneLabel,
      inviteCode: inviteCode ?? this.inviteCode,
      memberCount: memberCount ?? this.memberCount,
      activeCoordinatorCount:
          activeCoordinatorCount ?? this.activeCoordinatorCount,
      isVerified: isVerified ?? this.isVerified,
      description: description ?? this.description,
    );
  }
}
