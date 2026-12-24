import 'package:material_ui/material_ui.dart';

import '../../core/theme/callora_accessibility.dart';
import '../../core/theme/callora_spacing.dart';
import '../../core/theme/callora_theme.dart';

/// Visual hierarchy variants for [CalloraButton].
enum CalloraButtonVariant {
  primary,
  secondary,
  tonal,
  outlined,
  ghost,
  emergency,
}

/// Accessible button adhering to Callora's Design System spacing and touch targets.
class CalloraButton extends StatelessWidget {
  const CalloraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = CalloraButtonVariant.primary,
    this.expanded = false,
    this.isLoading = false,
    this.minHeight = CalloraAccessibility.minTapTarget,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final CalloraButtonVariant variant;
  final bool expanded;
  final bool isLoading;
  final double minHeight;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final (Color bg, Color fg, BorderSide? border) = switch (variant) {
      CalloraButtonVariant.primary => (colors.primary, colors.onPrimary, null),
      CalloraButtonVariant.secondary => (
          colors.secondary,
          colors.onSecondary,
          null
        ),
      CalloraButtonVariant.tonal => (
          colors.primaryContainer,
          colors.onPrimaryContainer,
          null
        ),
      CalloraButtonVariant.outlined => (
          Colors.transparent,
          colors.textPrimary,
          BorderSide(color: colors.borderStrong),
        ),
      CalloraButtonVariant.ghost => (Colors.transparent, colors.primary, null),
      CalloraButtonVariant.emergency => (
          colors.emergency,
          colors.onEmergency,
          null
        ),
    };

    final child = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          const SizedBox(width: CalloraSpacing.xs),
        ] else if (icon != null) ...[
          Icon(icon, size: 19, color: fg),
          const SizedBox(width: CalloraSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    final style = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return bg == Colors.transparent ? Colors.transparent : colors.border;
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.textMuted;
        }
        return fg;
      }),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(
        Size(expanded ? double.infinity : minHeight, minHeight),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: CalloraSpacing.md,
          vertical: CalloraSpacing.sm,
        ),
      ),
      side: border == null ? null : WidgetStatePropertyAll(border),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: CalloraRadii.button),
      ),
    );

    return Semantics(
      button: true,
      enabled: effectiveOnPressed != null,
      label: semanticLabel ?? label,
      child: ElevatedButton(
        onPressed: effectiveOnPressed,
        style: style,
        child: child,
      ),
    );
  }
}

/// High-visibility SOS trigger button with enlarged touch target.
class CalloraSosButton extends StatelessWidget {
  const CalloraSosButton({
    super.key,
    required this.onPressed,
    this.label = 'Send Emergency SOS',
    this.subtitle = 'Alerts coordinators & shares active zone beacon',
  });

  final VoidCallback? onPressed;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return Semantics(
      button: true,
      label: '$label. $subtitle',
      child: Material(
        color: colors.emergency,
        borderRadius: CalloraRadii.card,
        child: InkWell(
          onTap: onPressed,
          borderRadius: CalloraRadii.card,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: CalloraAccessibility.largeTapTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CalloraSpacing.md,
                vertical: CalloraSpacing.sm,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.onEmergency.withValues(alpha: 0.16),
                      borderRadius: CalloraRadii.button,
                    ),
                    child: Icon(
                      Icons.sos_rounded,
                      color: colors.onEmergency,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: CalloraSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: colors.onEmergency,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.onEmergency.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: colors.onEmergency,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
