import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/services/callora_error_and_analytics.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_state_views.dart';

/// Diagnostics screen for centralized error handling, crash reports,
/// privacy-conscious analytics, and event logging.
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  Widget build(BuildContext context) {
    final analytics = controller.analytics;

    return ListenableBuilder(
      listenable: Listenable.merge([controller, analytics]),
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(controller.strings.diagnosticsTitle),
            actions: [
              TextButton(
                onPressed: analytics.clearLogs,
                child: const Text('Clear'),
              ),
            ],
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Privacy-Conscious Telemetry',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Emails and phone numbers are automatically redacted before logging.',
                      style: context.textTheme.bodySmall,
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Anonymous Usage Analytics'),
                      value: analytics.analyticsEnabled,
                      onChanged: analytics.setAnalyticsEnabled,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Local Crash Reporting'),
                      value: analytics.crashReportingEnabled,
                      onChanged: analytics.setCrashReportingEnabled,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: CalloraButton(
                      label: 'Log Sample Event',
                      variant: CalloraButtonVariant.tonal,
                      onPressed: () {
                        analytics.logEvent(
                          'diagnostic_ping',
                          category: 'system',
                          summary:
                              'Checked by user@example.com on +1 (555) 123-4567',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: CalloraSpacing.xs),
                  Expanded(
                    child: CalloraButton(
                      label: 'Simulate Error',
                      variant: CalloraButtonVariant.outlined,
                      onPressed: () {
                        analytics.recordError(
                          StateError('Simulated sync failure'),
                          StackTrace.current,
                          contextLabel: 'diagnostics_test',
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: CalloraSpacing.md),
              Text(
                'Crash Reports (${analytics.crashReports.length})',
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: CalloraSpacing.xs),
              if (analytics.crashReports.isEmpty)
                const CalloraCard(
                  child: CalloraEmptyStateView(
                    icon: Icons.verified_user_outlined,
                    title: 'No crash reports',
                    message: 'Captured framework and async errors appear here.',
                  ),
                )
              else
                ...analytics.crashReports.map(
                  (report) => Padding(
                    padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
                    child: CalloraCard(
                      accentColor: context.calloraColors.emergency,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.contextLabel,
                            style: context.textTheme.titleSmall,
                          ),
                          Text(
                            report.message,
                            style: context.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            report.stackPreview,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: CalloraSpacing.md),
              Text(
                'Event Logs (${analytics.events.length})',
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: CalloraSpacing.xs),
              if (analytics.events.isEmpty)
                const CalloraCard(
                  child: CalloraEmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'No events logged yet',
                    message: 'Navigation, privacy, and sync events appear here.',
                  ),
                )
              else
                ...analytics.events.map(
                  (event) => Padding(
                    padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
                    child: CalloraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CalloraToneChip(
                                label: event.level.name.toUpperCase(),
                                tone: switch (event.level) {
                                  CalloraLogLevel.info => CalloraTone.info,
                                  CalloraLogLevel.warning =>
                                    CalloraTone.warning,
                                  CalloraLogLevel.error =>
                                    CalloraTone.emergency,
                                },
                              ),
                              const SizedBox(width: CalloraSpacing.xs),
                              Expanded(
                                child: Text(
                                  event.eventName,
                                  style: context.textTheme.titleSmall,
                                ),
                              ),
                              Text(
                                event.timestampLabel,
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (event.summary.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              event.summary,
                              style: context.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
