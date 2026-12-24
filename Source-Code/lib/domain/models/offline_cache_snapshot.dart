/// Snapshot summarizing locally cached Callora offline data (Phase 20).
class OfflineCacheSnapshot {
  const OfflineCacheSnapshot({
    required this.lastSyncedLabel,
    required this.emergencyContactCount,
    required this.announcementCount,
    required this.incidentInstructionCount,
    required this.communityName,
    required this.estimatedSizeKb,
    this.isOfflineModeSimulated = false,
  });

  final String lastSyncedLabel;
  final int emergencyContactCount;
  final int announcementCount;
  final int incidentInstructionCount;
  final String communityName;
  final int estimatedSizeKb;
  final bool isOfflineModeSimulated;

  OfflineCacheSnapshot copyWith({
    String? lastSyncedLabel,
    int? emergencyContactCount,
    int? announcementCount,
    int? incidentInstructionCount,
    String? communityName,
    int? estimatedSizeKb,
    bool? isOfflineModeSimulated,
  }) {
    return OfflineCacheSnapshot(
      lastSyncedLabel: lastSyncedLabel ?? this.lastSyncedLabel,
      emergencyContactCount:
          emergencyContactCount ?? this.emergencyContactCount,
      announcementCount: announcementCount ?? this.announcementCount,
      incidentInstructionCount:
          incidentInstructionCount ?? this.incidentInstructionCount,
      communityName: communityName ?? this.communityName,
      estimatedSizeKb: estimatedSizeKb ?? this.estimatedSizeKb,
      isOfflineModeSimulated:
          isOfflineModeSimulated ?? this.isOfflineModeSimulated,
    );
  }
}
