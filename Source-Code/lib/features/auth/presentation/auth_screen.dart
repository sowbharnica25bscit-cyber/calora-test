import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Authentication screen allowing residents and coordinators to sign in or join
/// a local neighborhood network with role-based access selection.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Aarav Menon');
  final _codeController = TextEditingController(text: 'OAK-402');
  final _pinController = TextEditingController(text: '4021');
  UserRole _selectedRole = UserRole.blockCoordinator;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _submit({bool skipOnboarding = false}) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.controller.signIn(
      fullName: _nameController.text,
      communityCode: _codeController.text,
      role: _selectedRole,
      skipOnboarding: skipOnboarding,
    );
    final nextRoute = widget.controller.nextRequiredRoute;
    Navigator.of(context).pushReplacementNamed(nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(CalloraSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CalloraIconBadge(
                          icon: CalloraIcons.brandBeacon,
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          size: 48,
                          iconSize: 26,
                        ),
                        const SizedBox(width: CalloraSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sign in to Callora',
                                style: context.textTheme.headlineMedium,
                              ),
                              Text(
                                'Connect with your neighborhood mutual-aid network',
                                style: context.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: CalloraSpacing.lg),
                    CalloraCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CalloraTextField(
                            label: 'Full Name',
                            hintText: 'Enter your resident or responder name',
                            prefixIcon: CalloraIcons.profile,
                            controller: _nameController,
                            validator: (value) {
                              if (value == null || value.trim().length < 2) {
                                return 'Enter at least 2 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: CalloraSpacing.md),
                          CalloraTextField(
                            label: 'Community Invite Code',
                            hintText: 'e.g. OAK-402',
                            helperText:
                                'Issued by your Block Coordinator or Community Admin',
                            prefixIcon: CalloraIcons.community,
                            controller: _codeController,
                            validator: (value) {
                              if (value == null || value.trim().length < 3) {
                                return 'Enter a valid neighborhood invite code';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: CalloraSpacing.md),
                          CalloraTextField(
                            label: 'Verification Passcode',
                            hintText: '4-digit local access PIN',
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: true,
                            keyboardType: TextInputType.number,
                            controller: _pinController,
                            validator: (value) {
                              if (value == null || value.trim().length < 4) {
                                return 'Enter a 4-digit passcode';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: CalloraSpacing.md),
                          Text(
                            'Access Role',
                            style: context.textTheme.titleSmall,
                          ),
                          const SizedBox(height: CalloraSpacing.xs),
                          Wrap(
                            spacing: CalloraSpacing.xs,
                            runSpacing: CalloraSpacing.xs,
                            children: UserRole.values.map((role) {
                              return CalloraFilterChip(
                                label: role.shortLabel,
                                icon: CalloraIcons.forRole(role),
                                selected: _selectedRole == role,
                                onSelected: () =>
                                    setState(() => _selectedRole = role),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: CalloraSpacing.xs),
                          Text(
                            _selectedRole.description,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CalloraSpacing.md),
                    CalloraButton(
                      label: 'Continue to Callora',
                      icon: Icons.login_rounded,
                      expanded: true,
                      onPressed: () => _submit(),
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraButton(
                      label: 'Quick Preview (Skip Onboarding)',
                      variant: CalloraButtonVariant.outlined,
                      expanded: true,
                      onPressed: () => _submit(skipOnboarding: true),
                    ),
                    const SizedBox(height: CalloraSpacing.md),
                    CalloraStatusBanner(
                      title: 'Offline-first emergency readiness',
                      subtitle:
                          'Verified emergency contacts and local safety checklists stay cached on your device even when cellular data drops.',
                      icon: CalloraIcons.verified,
                      tone: CalloraTone.primary,
                    ),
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
