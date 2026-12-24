import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/enums/user_role.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

enum _AuthMethod { emailPassword, phoneNumber, google }

/// Phase 7: Authentication supporting email/password, phone OTP, and Google
/// sign-in with validation, loading states, password recovery, and error handling.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _phoneFormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController(text: 'Aarav Menon');
  final _emailController =
      TextEditingController(text: 'aarav.menon@oakridge.org');
  final _passwordController = TextEditingController(text: 'Callora#2026');
  final _phoneController = TextEditingController(text: '+1 (555) 234-8910');
  final _otpController = TextEditingController(text: '482910');
  final _googleEmailController =
      TextEditingController(text: 'aarav.menon@gmail.com');

  _AuthMethod _method = _AuthMethod.emailPassword;
  UserRole _selectedRole = UserRole.blockCoordinator;
  bool _isSignUpMode = false;
  bool _obscurePassword = true;
  bool _otpSent = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _googleEmailController.dispose();
    super.dispose();
  }

  void _clearMessages() {
    _errorMessage = null;
    _infoMessage = null;
  }

  Future<void> _handleEmailAuth() async {
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isLoading = true;
      _clearMessages();
    });

    final result = await widget.controller.signInWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
      fullName: _isSignUpMode ? _nameController.text : '',
      isSignUp: _isSignUpMode,
      role: _selectedRole,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      setState(() => _errorMessage = result.message);
      return;
    }

    Navigator.of(context).pushReplacementNamed(
      widget.controller.nextRequiredRoute,
    );
  }

  Future<void> _handleSendOtp() async {
    if (!(_phoneFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isLoading = true;
      _clearMessages();
    });

    final result = await widget.controller.sendPhoneOtp(
      phone: _phoneController.text,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result.isSuccess) {
        _otpSent = true;
        _infoMessage = result.message;
      } else {
        _errorMessage = result.message;
      }
    });
  }

  Future<void> _handleVerifyOtp() async {
    if (!(_phoneFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isLoading = true;
      _clearMessages();
    });

    final result = await widget.controller.verifyPhoneOtp(
      phone: _phoneController.text,
      otpCode: _otpController.text,
      role: _selectedRole,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      setState(() => _errorMessage = result.message);
      return;
    }

    Navigator.of(context).pushReplacementNamed(
      widget.controller.nextRequiredRoute,
    );
  }

  Future<void> _handleGoogleSignIn({bool simulateFailure = false}) async {
    setState(() {
      _isLoading = true;
      _clearMessages();
    });

    final result = await widget.controller.signInWithGoogle(
      googleAccountEmail: _googleEmailController.text,
      role: _selectedRole,
      simulateFailure: simulateFailure,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      setState(() => _errorMessage = result.message);
      return;
    }

    Navigator.of(context).pushReplacementNamed(
      widget.controller.nextRequiredRoute,
    );
  }

  void _openPasswordRecoveryDialog() {
    final recoveryCtrl = TextEditingController(text: _emailController.text);
    final recoveryKey = GlobalKey<FormState>();
    var isSending = false;
    String? dialogError;
    String? dialogSuccess;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Reset Password'),
              content: Form(
                key: recoveryKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Enter the email linked to your Callora account to receive recovery instructions.',
                    ),
                    const SizedBox(height: CalloraSpacing.sm),
                    CalloraTextField(
                      label: 'Recovery Email',
                      hintText: 'name@example.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      controller: recoveryCtrl,
                      validator: (v) {
                        if (v == null ||
                            !v.contains('@') ||
                            !v.contains('.')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: CalloraSpacing.sm),
                      CalloraStatusBanner(
                        title: 'Recovery Failed',
                        subtitle: dialogError!,
                        icon: Icons.error_outline_rounded,
                        tone: CalloraTone.emergency,
                      ),
                    ],
                    if (dialogSuccess != null) ...[
                      const SizedBox(height: CalloraSpacing.sm),
                      CalloraStatusBanner(
                        title: 'Recovery Email Sent',
                        subtitle: dialogSuccess!,
                        icon: CalloraIcons.checkCircle,
                        tone: CalloraTone.success,
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSending
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Close'),
                ),
                CalloraButton(
                  label: 'Send Reset Link',
                  isLoading: isSending,
                  onPressed: isSending
                      ? null
                      : () async {
                          if (!(recoveryKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setDialogState(() {
                            isSending = true;
                            dialogError = null;
                            dialogSuccess = null;
                          });
                          final res =
                              await widget.controller.requestPasswordReset(
                            email: recoveryCtrl.text,
                          );
                          if (!dialogContext.mounted) return;
                          setDialogState(() {
                            isSending = false;
                            if (res.isSuccess) {
                              dialogSuccess = res.message;
                            } else {
                              dialogError = res.message;
                            }
                          });
                        },
                ),
              ],
            );
          },
        );
      },
    );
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
              constraints: const BoxConstraints(maxWidth: 480),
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
                              'Choose Email, Phone OTP, or Google account',
                              style: context.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CalloraSpacing.md),
                  SegmentedButton<_AuthMethod>(
                    segments: const [
                      ButtonSegment(
                        value: _AuthMethod.emailPassword,
                        icon: Icon(Icons.email_outlined),
                        label: Text('Email'),
                      ),
                      ButtonSegment(
                        value: _AuthMethod.phoneNumber,
                        icon: Icon(Icons.sms_outlined),
                        label: Text('Phone'),
                      ),
                      ButtonSegment(
                        value: _AuthMethod.google,
                        icon: Icon(Icons.account_circle_outlined),
                        label: Text('Google'),
                      ),
                    ],
                    selected: {_method},
                    onSelectionChanged: _isLoading
                        ? null
                        : (selection) => setState(() {
                              _method = selection.first;
                              _clearMessages();
                            }),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: CalloraSpacing.md),
                    CalloraStatusBanner(
                      title: 'Authentication Error',
                      subtitle: _errorMessage!,
                      icon: Icons.error_outline_rounded,
                      tone: CalloraTone.emergency,
                      trailing: IconButton(
                        tooltip: 'Dismiss error',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _errorMessage = null),
                      ),
                    ),
                  ],
                  if (_infoMessage != null) ...[
                    const SizedBox(height: CalloraSpacing.md),
                    CalloraStatusBanner(
                      title: 'Verification Update',
                      subtitle: _infoMessage!,
                      icon: CalloraIcons.checkCircle,
                      tone: CalloraTone.success,
                    ),
                  ],
                  const SizedBox(height: CalloraSpacing.md),
                  CalloraCard(
                    child: switch (_method) {
                      _AuthMethod.emailPassword => _buildEmailForm(),
                      _AuthMethod.phoneNumber => _buildPhoneForm(),
                      _AuthMethod.google => _buildGooglePanel(),
                    },
                  ),
                  const SizedBox(height: CalloraSpacing.md),
                  CalloraCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Community Role Profile',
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
                  const CalloraStatusBanner(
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
    );
  }

  Widget _buildEmailForm() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _isSignUpMode ? 'Create Account' : 'Email Sign-In',
                  style: context.textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () => setState(() {
                          _isSignUpMode = !_isSignUpMode;
                          _clearMessages();
                        }),
                child: Text(
                  _isSignUpMode ? 'Use existing account' : 'Create account',
                ),
              ),
            ],
          ),
          if (_isSignUpMode) ...[
            const SizedBox(height: CalloraSpacing.xs),
            CalloraTextField(
              label: 'Full Name',
              hintText: 'Enter your full name',
              prefixIcon: CalloraIcons.profile,
              controller: _nameController,
              validator: (v) {
                if (!_isSignUpMode) return null;
                if (v == null || v.trim().length < 2) {
                  return 'Enter at least 2 characters';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: CalloraSpacing.sm),
          CalloraTextField(
            label: 'Email Address',
            hintText: 'resident@neighborhood.org',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: CalloraSpacing.sm),
          CalloraTextField(
            label: 'Password',
            hintText: 'Minimum 6 characters',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            controller: _passwordController,
            suffixIcon: IconButton(
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: CalloraSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _isLoading ? null : _openPasswordRecoveryDialog,
              child: const Text('Forgot Password?'),
            ),
          ),
          const SizedBox(height: CalloraSpacing.xs),
          CalloraButton(
            label: _isSignUpMode
                ? 'Create Callora Account'
                : 'Sign In with Email',
            icon: Icons.login_rounded,
            isLoading: _isLoading,
            expanded: true,
            onPressed: _handleEmailAuth,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneForm() {
    return Form(
      key: _phoneFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Phone Verification Sign-In',
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: CalloraSpacing.sm),
          CalloraTextField(
            label: 'Phone Number',
            hintText: '+1 (555) 234-8910',
            helperText: 'We will send a 6-digit SMS verification code',
            prefixIcon: CalloraIcons.phone,
            keyboardType: TextInputType.phone,
            controller: _phoneController,
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length < 10) {
                return 'Enter a valid 10+ digit phone number';
              }
              return null;
            },
          ),
          if (_otpSent) ...[
            const SizedBox(height: CalloraSpacing.sm),
            CalloraTextField(
              label: '6-Digit Verification Code',
              hintText: '482910',
              helperText: 'Enter 000000 to preview invalid-code handling',
              prefixIcon: Icons.password_rounded,
              keyboardType: TextInputType.number,
              controller: _otpController,
              validator: (value) {
                if (!_otpSent) return null;
                if (!RegExp(r'^\d{6}$').hasMatch((value ?? '').trim())) {
                  return 'Enter a 6-digit verification code';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: CalloraSpacing.md),
          if (!_otpSent)
            CalloraButton(
              label: 'Send OTP Code',
              icon: Icons.sms_outlined,
              isLoading: _isLoading,
              expanded: true,
              onPressed: _handleSendOtp,
            )
          else ...[
            CalloraButton(
              label: 'Verify Code & Sign In',
              icon: CalloraIcons.checkCircle,
              isLoading: _isLoading,
              expanded: true,
              onPressed: _handleVerifyOtp,
            ),
            const SizedBox(height: CalloraSpacing.xs),
            CalloraButton(
              label: 'Resend Code',
              variant: CalloraButtonVariant.ghost,
              expanded: true,
              onPressed: _isLoading ? null : _handleSendOtp,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGooglePanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Continue with Google Account',
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: CalloraSpacing.xs),
        Text(
          'Sign in using your verified Google workspace or personal address to synchronize community roles.',
          style: context.textTheme.bodyMedium,
        ),
        const SizedBox(height: CalloraSpacing.sm),
        CalloraTextField(
          label: 'Google Account',
          hintText: 'name@gmail.com',
          prefixIcon: Icons.account_circle_outlined,
          keyboardType: TextInputType.emailAddress,
          controller: _googleEmailController,
        ),
        const SizedBox(height: CalloraSpacing.md),
        CalloraButton(
          label: 'Continue with Google',
          icon: Icons.g_mobiledata_rounded,
          isLoading: _isLoading,
          expanded: true,
          onPressed: () => _handleGoogleSignIn(),
        ),
        const SizedBox(height: CalloraSpacing.xs),
        CalloraButton(
          label: 'Simulate Connection Error',
          variant: CalloraButtonVariant.outlined,
          expanded: true,
          onPressed: _isLoading
              ? null
              : () => _handleGoogleSignIn(simulateFailure: true),
        ),
      ],
    );
  }
}
