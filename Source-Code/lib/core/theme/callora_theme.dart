import 'package:material_ui/material_ui.dart';

import 'callora_accessibility.dart';
import 'callora_colors.dart';
import 'callora_spacing.dart';
import 'callora_typography.dart';

/// Builds Material 3 light, dark, and high-contrast [ThemeData] for Callora.
abstract final class CalloraTheme {
  static ThemeData build({
    required Brightness brightness,
    bool highContrast = false,
    bool largeTouchTargets = false,
  }) {
    final tokens = switch ((brightness, highContrast)) {
      (Brightness.light, false) => CalloraColorTokens.light,
      (Brightness.light, true) => CalloraColorTokens.lightHighContrast,
      (Brightness.dark, false) => CalloraColorTokens.dark,
      (Brightness.dark, true) => CalloraColorTokens.darkHighContrast,
    };

    final textTheme = CalloraTypography.buildTextTheme(
      textPrimary: tokens.textPrimary,
      textSecondary: tokens.textSecondary,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      primaryContainer: tokens.primaryContainer,
      onPrimaryContainer: tokens.onPrimaryContainer,
      secondary: tokens.secondary,
      onSecondary: tokens.onSecondary,
      secondaryContainer: tokens.secondaryContainer,
      onSecondaryContainer: tokens.onSecondaryContainer,
      tertiary: tokens.info,
      onTertiary: tokens.onPrimary,
      tertiaryContainer: tokens.infoContainer,
      onTertiaryContainer: tokens.onInfoContainer,
      error: tokens.emergency,
      onError: tokens.onEmergency,
      errorContainer: tokens.emergencyContainer,
      onErrorContainer: tokens.onEmergencyContainer,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.borderStrong,
      outlineVariant: tokens.border,
      surfaceContainerLowest: tokens.background,
      surfaceContainerLow: tokens.surface,
      surfaceContainer: tokens.surfaceMuted,
      surfaceContainerHigh: tokens.surfaceElevated,
    );

    final minTapHeight = CalloraAccessibility.effectiveTapTarget(
      largeTouchTargets: largeTouchTargets,
    );
    final borderWidth = highContrast ? 1.8 : 1.0;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.background,
      textTheme: textTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.surface,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(
          bottom: BorderSide(color: tokens.border, width: borderWidth),
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: CalloraRadii.card,
          side: BorderSide(color: tokens.border, width: borderWidth),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.primaryContainer,
        surfaceTintColor: Colors.transparent,
        height: largeTouchTargets ? 76 : 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: isSelected ? tokens.onPrimaryContainer : tokens.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? tokens.onPrimaryContainer : tokens.textSecondary,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: CalloraSpacing.md,
          vertical: CalloraSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: CalloraRadii.input,
          borderSide: BorderSide(color: tokens.border, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: CalloraRadii.input,
          borderSide: BorderSide(color: tokens.border, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: CalloraRadii.input,
          borderSide: BorderSide(color: tokens.primary, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: CalloraRadii.input,
          borderSide: BorderSide(color: tokens.emergency, width: 1.8),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: Size(minTapHeight, minTapHeight),
          shape: RoundedRectangleBorder(borderRadius: CalloraRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(minTapHeight, minTapHeight),
          shape: RoundedRectangleBorder(borderRadius: CalloraRadii.button),
          side: BorderSide(color: tokens.borderStrong, width: borderWidth),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: Size(minTapHeight, minTapHeight),
          shape: RoundedRectangleBorder(borderRadius: CalloraRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surfaceMuted,
        selectedColor: tokens.primaryContainer,
        side: BorderSide(color: tokens.border, width: borderWidth),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: CalloraSpacing.xs,
          vertical: CalloraSpacing.xxs,
        ),
        shape: RoundedRectangleBorder(borderRadius: CalloraRadii.badge),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: borderWidth,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.surface,
        ),
        shape: RoundedRectangleBorder(borderRadius: CalloraRadii.button),
      ),
    );
  }
}

/// Convenient [BuildContext] accessors for Callora design tokens.
extension CalloraThemeContextX on BuildContext {
  CalloraColorTokens get calloraColors =>
      Theme.of(this).extension<CalloraColorTokens>() ??
      CalloraColorTokens.light;

  TextTheme get textTheme => Theme.of(this).textTheme;
}
