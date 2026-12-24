import 'package:material_ui/material_ui.dart';

import '../../core/theme/callora_icons.dart';
import '../../core/theme/callora_spacing.dart';
import '../../core/theme/callora_theme.dart';
import '../../domain/enums/user_role.dart';
import '../../domain/models/alert_item.dart';
import '../../domain/models/member_profile.dart';

/// Base surface card with consistent Callora border, spacing, and optional accent strip.
class CalloraCard extends StatelessWidget {
  const CalloraCard({
    super.key,
    required this.child,
    this.padding = CalloraSpacing.cardPadding,
    this.onTap,
    this.accentColor,
    this.backgroundColor,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? accentColor;
  final Color? backgroundColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final cardShape = RoundedRectangleBorder(
      borderRadius: CalloraRadii.card,
      side: BorderSide(color: colors.border),
    );

    Widget content = Padding(padding: padding, child: child);
    if (accentColor != null) {
      content = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(CalloraRadii.lg),
                ),
              ),
            ),
            Expanded(child: content),
          ],
        ),
      );
    }

    final material = Material(
      color: backgroundColor ?? colors.surface,
      shape: cardShape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              child: content,
            ),
    );

    if (semanticLabel == null) return material;
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: material,
    );
  }
}

/// Semantic tone used by [CalloraStatusBanner] and badges.
enum CalloraTone { primary, info, success, warning, emergency }

/// Compact tonal status banner for location sharing, readiness, or RBAC hints.
class CalloraStatusBanner extends StatelessWidget {
  const CalloraStatusBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.tone = CalloraTone.info,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final CalloraTone tone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _resolveToneColors(context, tone);
    return Container(
      padding: const EdgeInsets.all(CalloraSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: CalloraRadii.card,
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, color: fg, size: 20),
          ),
          const SizedBox(width: CalloraSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textTheme.titleSmall?.copyWith(color: fg),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: fg.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: CalloraSpacing.xs),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Tonal badge displaying a member's Callora role cleanly.
class CalloraRoleBadge extends StatelessWidget {
  const CalloraRoleBadge({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final tone = switch (role) {
      UserRole.resident => CalloraTone.info,
      UserRole.blockCoordinator => CalloraTone.primary,
      UserRole.communityAdmin => CalloraTone.warning,
      UserRole.emergencyResponder => CalloraTone.emergency,
    };
    return CalloraToneChip(
      label: role.shortLabel,
      icon: CalloraIcons.forRole(role),
      tone: tone,
    );
  }
}

/// Tonal badge displaying an alert's severity tier.
class CalloraSeverityBadge extends StatelessWidget {
  const CalloraSeverityBadge({super.key, required this.severity});

  final AlertSeverity severity;

  @override
  Widget build(BuildContext context) {
    final tone = switch (severity) {
      AlertSeverity.critical => CalloraTone.emergency,
      AlertSeverity.urgent => CalloraTone.warning,
      AlertSeverity.advisory => CalloraTone.info,
    };
    return CalloraToneChip(
      label: severity.label,
      icon: CalloraIcons.forAlertSeverity(severity),
      tone: tone,
    );
  }
}

/// Shared small tonal chip used across role, alert, and verification tags.
class CalloraToneChip extends StatelessWidget {
  const CalloraToneChip({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final CalloraTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _resolveToneColors(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CalloraSpacing.xs,
        vertical: CalloraSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: CalloraRadii.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(color: fg),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Consistent member photograph / preset avatar with offline initials fallback.
class CalloraMemberAvatar extends StatelessWidget {
  const CalloraMemberAvatar({
    super.key,
    required this.member,
    this.radius = 22,
  });

  final MemberProfile member;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final presetColor = Color(member.photoPreset.colorValue);
    final hasPhotoUrl = member.photoUrl.trim().startsWith('http');

    return CircleAvatar(
      radius: radius,
      backgroundColor: presetColor.withValues(alpha: 0.16),
      foregroundColor: presetColor,
      child: hasPhotoUrl
          ? ClipOval(
              child: Image.network(
                member.photoUrl.trim(),
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Text(
                  member.initials,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          : Text(
              member.initials,
              style: context.textTheme.titleMedium?.copyWith(
                color: presetColor,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

(Color bg, Color fg) _resolveToneColors(
  BuildContext context,
  CalloraTone tone,
) {
  final colors = context.calloraColors;
  return switch (tone) {
    CalloraTone.primary => (colors.primaryContainer, colors.onPrimaryContainer),
    CalloraTone.info => (colors.infoContainer, colors.onInfoContainer),
    CalloraTone.success => (colors.successContainer, colors.onSuccessContainer),
    CalloraTone.warning => (colors.warningContainer, colors.onWarningContainer),
    CalloraTone.emergency => (
        colors.emergencyContainer,
        colors.onEmergencyContainer,
      ),
  };
}
