import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';

/// Phase 6: Three-step onboarding flow explaining local community coordination,
/// emergency contact management, and safety alerts.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingStep> _steps = [
    _OnboardingStep(
      icon: CalloraIcons.community,
      eyebrow: 'Step 1 of 3 • Community Coordination',
      title: 'Local Community Coordination',
      body:
          'Connect with verified neighbors in your sector, read pinned community announcements, and coordinate mutual aid with Block Coordinators and Responders.',
      bullets: [
        'Sector-wide announcements & utility advisories',
        'Live neighbor availability & wellness check-ins',
        'Clear Role-Based Access across residents and coordinators',
      ],
      highlight: 'Trusted local channels stay organized during disruptions.',
    ),
    _OnboardingStep(
      icon: CalloraIcons.contacts,
      eyebrow: 'Step 2 of 3 • Emergency Contacts',
      title: 'Emergency Contact Management',
      body:
          'Keep regional dispatch, medical triage, neighborhood watch, utility crews, and personal family ICE numbers prioritized and reachable in one tap.',
      bullets: [
        'Pin primary ICE contacts at the top of your directory',
        'Filter immediately by Medical, Fire & Rescue, Watch, or Family',
        'Offline-cached contact list works even with weak signal',
      ],
      highlight: 'Designed for calm, instant access under stress.',
    ),
    _OnboardingStep(
      icon: CalloraIcons.alerts,
      eyebrow: 'Step 3 of 3 • Safety Alerts & Privacy',
      title: 'Safety Alerts & Location Sharing',
      body:
          'Receive tiered Critical SOS, Urgent, and Advisory safety alerts while keeping your daily location approximate until an emergency triggers.',
      bullets: [
        'Three clear alert tiers with responder acknowledgment status',
        'Approximate zone sharing by default for everyday privacy',
        'Optional Critical SOS override shares an exact responder beacon',
      ],
      highlight: 'You stay in control of precision and visibility.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    widget.controller.completeOnboarding();
    Navigator.of(context).pushReplacementNamed(
      widget.controller.hasJoinedCommunity
          ? AppRoutes.dashboard
          : AppRoutes.communityOnboarding,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final isLast = _currentPage == _steps.length - 1;
    final finishLabel = widget.controller.hasJoinedCommunity
        ? 'Enter Dashboard'
        : 'Choose Community';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to Callora'),
        actions: [
          TextButton(
            onPressed: _finishOnboarding,
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: const EdgeInsets.all(CalloraSpacing.lg),
              child: Column(
                children: [
                  CalloraStatusBanner(
                    title:
                        'Signed in as ${widget.controller.currentUser.fullName}',
                    subtitle:
                        '${widget.controller.authProviderLabel} • ${widget.controller.currentRole.label}',
                    icon: CalloraIcons.forRole(widget.controller.currentRole),
                    tone: CalloraTone.primary,
                  ),
                  const SizedBox(height: CalloraSpacing.md),
                  LinearProgressIndicator(
                    value: (_currentPage + 1) / _steps.length,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(CalloraRadii.pill),
                    backgroundColor: colors.surfaceMuted,
                    color: colors.primary,
                  ),
                  const SizedBox(height: CalloraSpacing.md),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _steps.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final step = _steps[index];
                        return CalloraCard(
                          padding: const EdgeInsets.all(CalloraSpacing.lg),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CalloraToneChip(
                                        label: step.eyebrow,
                                        tone: CalloraTone.primary,
                                      ),
                                      const SizedBox(height: CalloraSpacing.md),
                                      CalloraIconBadge(
                                        icon: step.icon,
                                        backgroundColor:
                                            colors.primaryContainer,
                                        foregroundColor:
                                            colors.onPrimaryContainer,
                                        size: 64,
                                        iconSize: 32,
                                      ),
                                      const SizedBox(height: CalloraSpacing.md),
                                      Text(
                                        step.title,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.headlineSmall,
                                      ),
                                      const SizedBox(height: CalloraSpacing.xs),
                                      Text(
                                        step.body,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: CalloraSpacing.md),
                                      ...step.bullets.map(
                                        (bullet) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: CalloraSpacing.xs,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                CalloraIcons.checkCircle,
                                                size: 18,
                                                color: colors.primary,
                                              ),
                                              const SizedBox(
                                                width: CalloraSpacing.xs,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  bullet,
                                                  style: context
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: colors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: CalloraSpacing.sm),
                                      CalloraToneChip(
                                        label: step.highlight,
                                        icon: CalloraIcons.verified,
                                        tone: CalloraTone.info,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: CalloraSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_steps.length, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? colors.primary : colors.borderStrong,
                          borderRadius:
                              BorderRadius.circular(CalloraRadii.pill),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: CalloraSpacing.lg),
                  Row(
                    children: [
                      if (_currentPage > 0) ...[
                        Expanded(
                          child: CalloraButton(
                            label: 'Back',
                            variant: CalloraButtonVariant.outlined,
                            onPressed: () {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: CalloraSpacing.sm),
                      ],
                      Expanded(
                        flex: 2,
                        child: CalloraButton(
                          label: isLast ? finishLabel : 'Next',
                          icon: isLast
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          expanded: true,
                          onPressed: isLast
                              ? _finishOnboarding
                              : () {
                                  _pageController.nextPage(
                                    duration:
                                        const Duration(milliseconds: 250),
                                    curve: Curves.easeOut,
                                  );
                                },
                        ),
                      ),
                    ],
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

class _OnboardingStep {
  const _OnboardingStep({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.bullets,
    required this.highlight,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String body;
  final List<String> bullets;
  final String highlight;
}
