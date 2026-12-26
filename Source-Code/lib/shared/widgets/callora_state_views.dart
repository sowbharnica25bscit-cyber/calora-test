import 'package:material_ui/material_ui.dart';

import '../../core/theme/callora_spacing.dart';
import '../../core/theme/callora_theme.dart';
import 'callora_buttons.dart';

/// Accessible loading state indicator shared across Callora async workflows.
class CalloraLoadingView extends StatelessWidget {
  const CalloraLoadingView({
    super.key,
    this.message = 'Loading community data...',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: message,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(CalloraSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: context.calloraColors.primary,
              ),
              const SizedBox(height: CalloraSpacing.md),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Accessible empty-state card with optional primary action.
class CalloraEmptyStateView extends StatelessWidget {
  const CalloraEmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return Semantics(
      container: true,
      label: '$title. $message',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(CalloraSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42, color: colors.textMuted),
              const SizedBox(height: CalloraSpacing.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: CalloraSpacing.xxs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: CalloraSpacing.md),
                CalloraButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: CalloraButtonVariant.tonal,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Accessible error-state view with retry trigger.
class CalloraErrorStateView extends StatelessWidget {
  const CalloraErrorStateView({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Try Again',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return Semantics(
      liveRegion: true,
      label: 'Error: $title. $message',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(CalloraSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 44,
                color: colors.emergency,
              ),
              const SizedBox(height: CalloraSpacing.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium?.copyWith(
                  color: colors.emergency,
                ),
              ),
              const SizedBox(height: CalloraSpacing.xxs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: CalloraSpacing.md),
                CalloraButton(
                  label: retryLabel,
                  icon: Icons.refresh_rounded,
                  variant: CalloraButtonVariant.outlined,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
