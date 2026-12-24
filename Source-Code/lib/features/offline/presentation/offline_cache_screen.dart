import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';

/// Phase 20: Offline & local storage screen inspecting cached emergency
/// contacts, recent announcements, community data, and incident instructions.
class OfflineCacheScreen extends StatelessWidget {
  const OfflineCacheScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final cache = controller.offlineCache;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Offline & Local Storage'),
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              CalloraStatusBanner(
                title: cache.isOfflineModeSimulated
                    ? 'Offline Mode Active (Using Local Cache)'
                    : 'Online • Local Cache Ready (${cache.estimatedSizeKb} KB)',
                subtitle: 'Last updated: ${cache.lastSyncedLabel}',
                icon: cache.isOfflineModeSimulated
                    ? Icons.cloud_off_rounded
                    : Icons.offline_pin_outlined,
                tone: cache.isOfflineModeSimulated
                    ? CalloraTone.warning
                    : CalloraTone.success,
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Simulate Offline Mode'),
                  subtitle: const Text(
                    'Preview Callora using cached contacts, notices, and incident instructions',
                  ),
                  value: cache.isOfflineModeSimulated,
                  onChanged: (_) => controller.toggleSimulatedOfflineMode(),
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cached Community Data',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    _CacheRow(
                      icon: CalloraIcons.community,
                      label: 'Community Profile',
                      value: cache.communityName,
                    ),
                    const Divider(),
                    _CacheRow(
                      icon: CalloraIcons.contacts,
                      label: 'Emergency Contacts',
                      value: '${cache.emergencyContactCount} cached',
                    ),
                    const Divider(),
                    _CacheRow(
                      icon: CalloraIcons.announcement,
                      label: 'Recent Announcements',
                      value: '${cache.announcementCount} cached',
                    ),
                    const Divider(),
                    _CacheRow(
                      icon: Icons.assignment_outlined,
                      label: 'Incident Instructions',
                      value: '${cache.incidentInstructionCount} cached',
                    ),
                    const Divider(),
                    _CacheRow(
                      icon: Icons.storage_rounded,
                      label: 'Estimated Local Storage',
                      value: '${cache.estimatedSizeKb} KB',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraButton(
                label: 'Sync & Refresh Offline Snapshot',
                icon: Icons.sync_rounded,
                expanded: true,
                onPressed: () {
                  controller.syncOfflineCache();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Offline emergency cache refreshed.'),
                    ),
                  );
                },
              ),
              const SizedBox(height: CalloraSpacing.xs),
              CalloraButton(
                label: 'Clear Local Cache',
                icon: Icons.delete_sweep_outlined,
                variant: CalloraButtonVariant.outlined,
                expanded: true,
                onPressed: controller.clearOfflineCache,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CacheRow extends StatelessWidget {
  const _CacheRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: CalloraSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.calloraColors.primary),
          const SizedBox(width: CalloraSpacing.sm),
          Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
          Text(value, style: context.textTheme.titleSmall),
        ],
      ),
    );
  }
}
