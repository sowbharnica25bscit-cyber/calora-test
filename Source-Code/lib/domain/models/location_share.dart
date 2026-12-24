/// Controls granularity of shared neighborhood location state.
enum LocationPrecision { approximateZone, exactBeacon }

extension LocationPrecisionX on LocationPrecision {
  String get label {
    switch (this) {
      case LocationPrecision.approximateZone:
        return 'Approximate Zone';
      case LocationPrecision.exactBeacon:
        return 'Exact Beacon';
    }
  }

  String get privacyHint {
    switch (this) {
      case LocationPrecision.approximateZone:
        return 'Shares block/sector name only until an SOS alert is active.';
      case LocationPrecision.exactBeacon:
        return 'Shares live GPS coordinates with verified coordinators & responders.';
    }
  }
}

/// Opt-in privacy-first location sharing state for the current member.
class LocationShare {
  const LocationShare({
    required this.isActive,
    required this.precision,
    required this.zoneLabel,
    required this.expiresInLabel,
    required this.emergencyOverrideEnabled,
    required this.activeWatchersCount,
  });

  final bool isActive;
  final LocationPrecision precision;
  final String zoneLabel;
  final String expiresInLabel;
  final bool emergencyOverrideEnabled;
  final int activeWatchersCount;

  LocationShare copyWith({
    bool? isActive,
    LocationPrecision? precision,
    String? zoneLabel,
    String? expiresInLabel,
    bool? emergencyOverrideEnabled,
    int? activeWatchersCount,
  }) {
    return LocationShare(
      isActive: isActive ?? this.isActive,
      precision: precision ?? this.precision,
      zoneLabel: zoneLabel ?? this.zoneLabel,
      expiresInLabel: expiresInLabel ?? this.expiresInLabel,
      emergencyOverrideEnabled:
          emergencyOverrideEnabled ?? this.emergencyOverrideEnabled,
      activeWatchersCount: activeWatchersCount ?? this.activeWatchersCount,
    );
  }
}
