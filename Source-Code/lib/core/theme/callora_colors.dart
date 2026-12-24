import 'package:material_ui/material_ui.dart';

/// Semantic design tokens for the Callora color palette across Light, Dark,
/// and High-Contrast accessibility modes.
@immutable
class CalloraColorTokens extends ThemeExtension<CalloraColorTokens> {
  const CalloraColorTokens({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceElevated,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.emergency,
    required this.onEmergency,
    required this.emergencyContainer,
    required this.onEmergencyContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceElevated;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color emergency;
  final Color onEmergency;
  final Color emergencyContainer;
  final Color onEmergencyContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;

  static const CalloraColorTokens light = CalloraColorTokens(
    primary: Color(0xFF0F766E),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFCCFBF1),
    onPrimaryContainer: Color(0xFF042F2E),
    secondary: Color(0xFFB45309),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFEF3C7),
    onSecondaryContainer: Color(0xFF451A03),
    background: Color(0xFFF6F9F9),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF4F4),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFD5E0E0),
    borderStrong: Color(0xFF94A3B8),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF334155),
    textMuted: Color(0xFF64748B),
    emergency: Color(0xFFB91C1C),
    onEmergency: Color(0xFFFFFFFF),
    emergencyContainer: Color(0xFFFEE2E2),
    onEmergencyContainer: Color(0xFF7F1D1D),
    warning: Color(0xFFD97706),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
    success: Color(0xFF15803D),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF14532D),
    info: Color(0xFF0369A1),
    infoContainer: Color(0xFFE0F2FE),
    onInfoContainer: Color(0xFF0C4A6E),
  );

  static const CalloraColorTokens dark = CalloraColorTokens(
    primary: Color(0xFF2DD4BF),
    onPrimary: Color(0xFF042F2E),
    primaryContainer: Color(0xFF115E59),
    onPrimaryContainer: Color(0xFFCCFBF1),
    secondary: Color(0xFFFBBF24),
    onSecondary: Color(0xFF451A03),
    secondaryContainer: Color(0xFF78350F),
    onSecondaryContainer: Color(0xFFFEF3C7),
    background: Color(0xFF0B1215),
    surface: Color(0xFF121D22),
    surfaceMuted: Color(0xFF18252B),
    surfaceElevated: Color(0xFF1E2D34),
    border: Color(0xFF283A43),
    borderStrong: Color(0xFF47606D),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    emergency: Color(0xFFF87171),
    onEmergency: Color(0xFF450A0A),
    emergencyContainer: Color(0xFF7F1D1D),
    onEmergencyContainer: Color(0xFFFEE2E2),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFEF3C7),
    success: Color(0xFF4ADE80),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFDCFCE7),
    info: Color(0xFF38BDF8),
    infoContainer: Color(0xFF0C4A6E),
    onInfoContainer: Color(0xFFE0F2FE),
  );

  static const CalloraColorTokens lightHighContrast = CalloraColorTokens(
    primary: Color(0xFF0B534D),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF99F6E4),
    onPrimaryContainer: Color(0xFF02201E),
    secondary: Color(0xFF92400E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFDE68A),
    onSecondaryContainer: Color(0xFF290F01),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF1F5F9),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFF475569),
    borderStrong: Color(0xFF0F172A),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF0F172A),
    textMuted: Color(0xFF334155),
    emergency: Color(0xFF991B1B),
    onEmergency: Color(0xFFFFFFFF),
    emergencyContainer: Color(0xFFFECACA),
    onEmergencyContainer: Color(0xFF450A0A),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFDE68A),
    onWarningContainer: Color(0xFF451A03),
    success: Color(0xFF166534),
    successContainer: Color(0xFFBBF7D0),
    onSuccessContainer: Color(0xFF052E16),
    info: Color(0xFF075985),
    infoContainer: Color(0xFFBAE6FD),
    onInfoContainer: Color(0xFF082F49),
  );

  static const CalloraColorTokens darkHighContrast = CalloraColorTokens(
    primary: Color(0xFF5EEAD4),
    onPrimary: Color(0xFF000000),
    primaryContainer: Color(0xFF134E4A),
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: Color(0xFFFCD34D),
    onSecondary: Color(0xFF000000),
    secondaryContainer: Color(0xFF78350F),
    onSecondaryContainer: Color(0xFFFFFFFF),
    background: Color(0xFF000000),
    surface: Color(0xFF0B1114),
    surfaceMuted: Color(0xFF141E24),
    surfaceElevated: Color(0xFF1B272E),
    border: Color(0xFF94A3B8),
    borderStrong: Color(0xFFFFFFFF),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFF1F5F9),
    textMuted: Color(0xFFCBD5E1),
    emergency: Color(0xFFFCA5A5),
    onEmergency: Color(0xFF000000),
    emergencyContainer: Color(0xFF7F1D1D),
    onEmergencyContainer: Color(0xFFFFFFFF),
    warning: Color(0xFFFCD34D),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFFFFFF),
    success: Color(0xFF86EFAC),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFFFFFFF),
    info: Color(0xFF7DD3FC),
    infoContainer: Color(0xFF0C4A6E),
    onInfoContainer: Color(0xFFFFFFFF),
  );

  @override
  CalloraColorTokens copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceElevated,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? emergency,
    Color? onEmergency,
    Color? emergencyContainer,
    Color? onEmergencyContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return CalloraColorTokens(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      emergency: emergency ?? this.emergency,
      onEmergency: onEmergency ?? this.onEmergency,
      emergencyContainer: emergencyContainer ?? this.emergencyContainer,
      onEmergencyContainer: onEmergencyContainer ?? this.onEmergencyContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  CalloraColorTokens lerp(
    covariant ThemeExtension<CalloraColorTokens>? other,
    double t,
  ) {
    if (other is! CalloraColorTokens) return this;
    return CalloraColorTokens(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      onSecondaryContainer:
          Color.lerp(onSecondaryContainer, other.onSecondaryContainer, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      emergency: Color.lerp(emergency, other.emergency, t)!,
      onEmergency: Color.lerp(onEmergency, other.onEmergency, t)!,
      emergencyContainer:
          Color.lerp(emergencyContainer, other.emergencyContainer, t)!,
      onEmergencyContainer:
          Color.lerp(onEmergencyContainer, other.onEmergencyContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
    );
  }
}
