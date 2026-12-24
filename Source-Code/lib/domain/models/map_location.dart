/// Types of safety and coordination pins shown on the Callora map (Phase 17).
enum MapLocationType {
  meetingPoint,
  shelter,
  safeLocation,
  incident,
}

extension MapLocationTypeX on MapLocationType {
  String get label {
    switch (this) {
      case MapLocationType.meetingPoint:
        return 'Meeting Point';
      case MapLocationType.shelter:
        return 'Shelter';
      case MapLocationType.safeLocation:
        return 'Safe Location';
      case MapLocationType.incident:
        return 'Incident';
    }
  }
}

/// A pin placed inside the community's normalized boundary map (0.0..1.0).
class MapLocationPin {
  const MapLocationPin({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.x,
    required this.y,
    required this.zoneLabel,
    this.capacityLabel = '',
    this.isActive = true,
  });

  final String id;
  final String title;
  final MapLocationType type;
  final String description;

  /// Normalized horizontal coordinate (0.0 left .. 1.0 right) inside boundary canvas.
  final double x;

  /// Normalized vertical coordinate (0.0 top .. 1.0 bottom) inside boundary canvas.
  final double y;
  final String zoneLabel;
  final String capacityLabel;
  final bool isActive;
}

/// Represents the polygon perimeter label of a neighborhood boundary.
class CommunityBoundary {
  const CommunityBoundary({
    required this.communityName,
    required this.sectorCode,
    required this.radiusLabel,
    required this.northLandmark,
    required this.southLandmark,
  });

  final String communityName;
  final String sectorCode;
  final String radiusLabel;
  final String northLandmark;
  final String southLandmark;
}
