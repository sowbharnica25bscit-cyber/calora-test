import 'package:material_ui/material_ui.dart';

/// Accessibility sizing, contrast, motion, and touch-target utilities.
abstract final class CalloraAccessibility {
  /// Minimum interactive target dimension per WCAG / Material guidelines.
  static const double minTapTarget = 48.0;

  /// Enlarged target dimension when large-touch-target mode is enabled
  /// or for critical emergency SOS triggers.
  static const double largeTapTarget = 56.0;

  static double effectiveTapTarget({required bool largeTouchTargets}) {
    return largeTouchTargets ? largeTapTarget : minTapTarget;
  }

  /// Respects both platform "reduce motion" and user preference in Settings.
  static bool shouldReduceMotion(
    BuildContext context, {
    bool userReduceMotion = false,
  }) {
    return userReduceMotion || MediaQuery.disableAnimationsOf(context);
  }

  /// Applies an accessible minimum text scale while honoring larger OS scaling.
  static TextScaler effectiveTextScaler(
    BuildContext context, {
    required bool largeTextMode,
  }) {
    final platformScaler = MediaQuery.textScalerOf(context);
    if (!largeTextMode) return platformScaler;
    final scaled = platformScaler.scale(1.0);
    if (scaled >= 1.15) return platformScaler;
    return const TextScaler.linear(1.15);
  }
}
