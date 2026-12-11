import 'package:flutter/material.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_inputs.dart';
import 'main_shell.dart';
import 'register_screen.dart';

/// 2. Login Screen — Dark editorial sign-in with validation & quick demo access.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(
    text: 'elena.vance@giglog.fm',
  );
  final _passwordController = TextEditingController(text: 'vinylnights');
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    GigLogScope.read(context).signIn(email: _emailController.text);
    setState(() => _submitting = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  void _enterDemo() {
    GigLogScope.read(context).signIn();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = AppSpacing.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.heroAmbientGradient,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryButtonGradient,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.graphic_eq_rounded,
                                color: AppColors.textPrimary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'GIGLOG',
                              style: AppTypography.titleLarge.copyWith(
                                letterSpacing: 3.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 34),
                        Text(
                          'WELCOME BACK',
                          style: AppTypography.labelCaps,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Step back into the crowd.',
                          style: AppTypography.displayMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Track upcoming tour drops, save dream venues, and archive every encore.',
                          style: AppTypography.bodyLarge,
                        ),
                        const SizedBox(height: 30),
                        GigTextField(
                          controller: _emailController,
                          label: 'Email Address',
                          hint: 'you@domain.com',
                          prefixIcon: Icons.alternate_email_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || !value.contains('@')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        GigTextField(
                          controller: _passwordController,
                          label: 'Password',
                          hint: 'Enter your password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: AppColors.textMuted,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Password reset link sent to your email.',
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Forgot password?',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.violetMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        GigPrimaryButton(
                          label: 'Sign In',
                          icon: Icons.login_rounded,
                          isLoading: _submitting,
                          onPressed: _handleSignIn,
                        ),
                        const SizedBox(height: 12),
                        GigSecondaryButton(
                          label: 'Continue as Demo Listener',
                          icon: Icons.bolt_rounded,
                          onPressed: _enterDemo,
                        ),
                        const SizedBox(height: 28),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'New to GigLog? ',
                                style: AppTypography.bodyMedium,
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Create account',
                                  style: AppTypography.titleMedium.copyWith(
                                    color: AppColors.violetMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
