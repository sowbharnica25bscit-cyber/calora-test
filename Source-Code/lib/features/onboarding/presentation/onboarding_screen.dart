import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';

/// Three-step onboarding screen introducing community coordination, emergency
/// contacts & alerts, and privacy-first location sharing.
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
      title: 'Coordinate Your Local Block',
      body:
          'Connect with verified neighbors, view pinned community announcements, and collaborate across Residents, Block Coordinators, Admins, and Responders.',
      highlight: 'Role-Based Access keeps community channels calm and trusted.',
    ),
    _OnboardingStep(
      icon: CalloraIcons.contacts,
      title: 'One-Tap Emergency Contacts & Alerts',
      body:
          'Keep prioritized medical, fire, watch, utility, and family contacts on standby alongside tiered Critical SOS, Urgent, and Advisory alerts.',
      highlight: 'Built for high legibility in stressful, low-light moments.',
    ),
    _OnboardingStep(
      icon: CalloraIcons.locationOn,
      title: 'Privacy-First Location Sharing',
      body:
          'Share only your approximate neighborhood zone by default, with time-boxed exact beacons reserved for active SOS emergencies.',
      highlight: 'You control zone vs. exact beacon precision anytime.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    widget.controller.completeOnboarding();
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final isLast = _currentPage == _steps.length - 1;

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
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(CalloraSpacing.lg),
              child: Column(
                children: [
                  CalloraStatusBanner(
                    title:
                        'Signed in as ${widget.controller.currentUser.fullName}',
                    subtitle:
                        '${widget.controller.activeCommunity.name} • ${widget.controller.currentRole.label}',
                    icon: CalloraIcons.forRole(widget.controller.currentRole),
                    tone: CalloraTone.primary,
                  ),
                  const SizedBox(height: CalloraSpacing.lg),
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
                          borderRadius: BorderRadius.circular(CalloraRadii.pill),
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
                          label: isLast ? 'Enter Dashboard' : 'Next',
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
    required this.title,
    required this.body,
    required this.highlight,
  });

  final IconData icon;
  final String title;
  final String body;
  final String highlight;
}
