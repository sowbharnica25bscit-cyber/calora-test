import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_accessibility.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../shared/widgets/callora_buttons.dart';

/// Phase 5: Polished launch screen introducing Callora and asynchronously
/// resolving authentication and onboarding status into the initial route.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  String _statusLabel = 'Checking authentication & onboarding status...';
  String? _errorMessage;
  bool _isResolving = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveStartup();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _resolveStartup() async {
    setState(() {
      _isResolving = true;
      _errorMessage = null;
      _statusLabel = 'Checking authentication & onboarding status...';
    });

    try {
      final targetRoute = await widget.controller.resolveStartupRoute();
      if (!mounted) return;

      final nextLabel = switch (targetRoute) {
        AppRoutes.dashboard => 'Welcome back — opening community dashboard',
        AppRoutes.onboarding => 'Preparing community onboarding',
        _ => 'Ready — sign in to your neighborhood',
      };
      setState(() => _statusLabel = nextLabel);

      await Navigator.of(context).pushReplacementNamed(targetRoute);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isResolving = false;
        _errorMessage = 'Unable to resolve startup state. Please retry.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final reduceMotion = CalloraAccessibility.shouldReduceMotion(
      context,
      userReduceMotion: widget.controller.reduceMotion,
    );

    if (reduceMotion && _pulseController.isAnimating) {
      _pulseController.stop();
    } else if (!reduceMotion && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.background,
              colors.primaryContainer.withValues(alpha: 0.45),
              colors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(CalloraSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    _CalloraBeaconEmblem(
                      animation: _pulseController,
                      reduceMotion: reduceMotion,
                    ),
                    const SizedBox(height: CalloraSpacing.lg),
                    Text(
                      'Callora',
                      style: context.textTheme.displaySmall?.copyWith(
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Text(
                      'Local community coordination, emergency contacts, and real-time neighborhood alerts.',
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyLarge?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(CalloraSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: CalloraRadii.card,
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          if (_isResolving) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: colors.primary,
                                  ),
                                ),
                                const SizedBox(width: CalloraSpacing.sm),
                                Flexible(
                                  child: Text(
                                    _statusLabel,
                                    style: context.textTheme.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: CalloraSpacing.sm),
                            Wrap(
                              spacing: CalloraSpacing.xs,
                              runSpacing: CalloraSpacing.xs,
                              alignment: WrapAlignment.center,
                              children: [
                                _StatusStepPill(
                                  label: widget.controller.isAuthenticated
                                      ? 'Session verified'
                                      : 'Session check',
                                  active: widget.controller.isAuthenticated,
                                ),
                                _StatusStepPill(
                                  label: widget.controller.hasCompletedOnboarding
                                      ? 'Onboarded'
                                      : 'Setup check',
                                  active:
                                      widget.controller.hasCompletedOnboarding,
                                ),
                              ],
                            ),
                          ] else if (_errorMessage != null) ...[
                            Text(
                              _errorMessage!,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: colors.emergency,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: CalloraSpacing.sm),
                            CalloraButton(
                              label: 'Retry Startup',
                              icon: Icons.refresh_rounded,
                              onPressed: _resolveStartup,
                              expanded: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: CalloraSpacing.md),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalloraBeaconEmblem extends StatelessWidget {
  const _CalloraBeaconEmblem({
    required this.animation,
    required this.reduceMotion,
  });

  final Animation<double> animation;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return Semantics(
      label: 'Callora community safety shield',
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final pulse = reduceMotion ? 0.5 : animation.value;
          final outerScale = 1.0 + (pulse * 0.08);
          final middleScale = 1.0 + (pulse * 0.04);

          return SizedBox(
            width: 148,
            height: 148,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: outerScale,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primary.withValues(alpha: 0.08),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                ),
                Transform.scale(
                  scale: middleScale,
                  child: Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primaryContainer,
                    ),
                  ),
                ),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primary,
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    CalloraIcons.brandBeacon,
                    size: 40,
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusStepPill extends StatelessWidget {
  const _StatusStepPill({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CalloraSpacing.sm,
        vertical: CalloraSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: active ? colors.successContainer : colors.surfaceMuted,
        borderRadius: BorderRadius.circular(CalloraRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 14,
            color: active ? colors.onSuccessContainer : colors.textMuted,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: active ? colors.onSuccessContainer : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
