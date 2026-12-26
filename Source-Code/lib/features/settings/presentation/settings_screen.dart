import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/l10n/callora_localizations.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Settings screen managing Dark Mode, Language & RTL layout, Accessibility
/// styles, Privacy & Permissions, Diagnostics, and session controls.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final strings = controller.strings;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.settingsTitle),
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(CalloraIcons.darkMode),
                        const SizedBox(width: CalloraSpacing.xs),
                        Text(
                          strings.appearanceTitle,
                          style: context.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {controller.themeMode},
                        onSelectionChanged: (modes) =>
                            controller.setThemeMode(modes.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.translate_rounded),
                        const SizedBox(width: CalloraSpacing.xs),
                        Expanded(
                          child: Text(
                            strings.languageLabel,
                            style: context.textTheme.titleMedium,
                          ),
                        ),
                        CalloraToneChip(
                          label: strings.rtlBadge,
                          tone: controller.language.isRtl
                              ? CalloraTone.warning
                              : CalloraTone.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    Wrap(
                      spacing: CalloraSpacing.xs,
                      runSpacing: CalloraSpacing.xs,
                      children: CalloraLanguage.values.map((lang) {
                        return CalloraFilterChip(
                          label: '${lang.nativeLabel} (${lang.code.toUpperCase()})',
                          selected: controller.language == lang,
                          onSelected: () => controller.setLanguage(lang),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    Text(
                      strings.screenReaderHint,
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(CalloraIcons.accessibility),
                        const SizedBox(width: CalloraSpacing.xs),
                        Text(
                          strings.accessibilityTitle,
                          style: context.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.xs),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('High Contrast Palette'),
                      subtitle: const Text(
                        'Boosts text, border, and emergency badge contrast',
                      ),
                      value: controller.highContrast,
                      onChanged: controller.setHighContrast,
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Large Touch Targets (56dp)'),
                      subtitle: const Text(
                        'Increases minimum button and navigation bar hit heights',
                      ),
                      value: controller.largeTouchTargets,
                      onChanged: controller.setLargeTouchTargets,
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Large Text Scale (1.15x)'),
                      subtitle: const Text(
                        'Enforces larger readable typography across screens',
                      ),
                      value: controller.largeTextMode,
                      onChanged: controller.setLargeTextMode,
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Reduce Motion'),
                      subtitle: const Text(
                        'Disables splash pulsing and screen transition fades',
                      ),
                      value: controller.reduceMotion,
                      onChanged: controller.setReduceMotion,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tools & Session',
                      style: context.textTheme.titleMedium,
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: strings.privacyTitle,
                      icon: Icons.shield_outlined,
                      variant: CalloraButtonVariant.tonal,
                      expanded: true,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.privacy),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: strings.diagnosticsTitle,
                      icon: Icons.analytics_outlined,
                      variant: CalloraButtonVariant.outlined,
                      expanded: true,
                      onPressed: () => Navigator.of(context)
                          .pushNamed(AppRoutes.diagnostics),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: 'Manage Push Notifications',
                      icon: Icons.notifications_outlined,
                      variant: CalloraButtonVariant.outlined,
                      expanded: true,
                      onPressed: () => Navigator.of(context)
                          .pushNamed(AppRoutes.notifications),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: 'Offline & Local Storage',
                      icon: Icons.offline_pin_outlined,
                      variant: CalloraButtonVariant.outlined,
                      expanded: true,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.offline),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: 'Admin & Moderator Tools',
                      icon: Icons.admin_panel_settings_outlined,
                      variant: CalloraButtonVariant.outlined,
                      expanded: true,
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.admin),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: 'Replay Onboarding Walkthrough',
                      icon: Icons.play_circle_outline_rounded,
                      variant: CalloraButtonVariant.tonal,
                      expanded: true,
                      onPressed: () {
                        controller.resetOnboarding();
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRoutes.onboarding,
                          (_) => false,
                        );
                      },
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label:
                          'Sign Out of ${controller.activeCommunity.inviteCode}',
                      icon: Icons.logout_rounded,
                      variant: CalloraButtonVariant.outlined,
                      expanded: true,
                      onPressed: () {
                        controller.signOut();
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRoutes.auth,
                          (_) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
