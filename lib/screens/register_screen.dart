import 'package:flutter/material.dart';
import '../data/mock_concerts.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_inputs.dart';
import 'main_shell.dart';

/// 3. Register Screen — Fan onboarding with genre taste selection.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _handleController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final Set<String> _selectedGenres = {'Synthwave', 'Indie'};
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _handleController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    GigLogScope.read(context).register(
      name: _nameController.text,
      handle: _handleController.text,
      email: _emailController.text,
      genres: _selectedGenres.toList(),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = AppSpacing.horizontalPadding(context);
    final genreChoices =
        MockData.allGenres.where((g) => g != 'All').toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'JOIN GIGLOG',
                      style: AppTypography.labelCaps,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Build your live music passport.',
                      style: AppTypography.displayMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Curate upcoming shows, track setlists, and preserve every concert memory.',
                      style: AppTypography.bodyLarge,
                    ),
                    const SizedBox(height: 26),
                    GigTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      hint: 'e.g. Elena Vance',
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v == null || v.trim().length < 2) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    GigTextField(
                      controller: _handleController,
                      label: 'Handle',
                      hint: '@elenav_live',
                      prefixIcon: Icons.tag_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v == null || v.trim().length < 3) {
                          return 'Choose a handle (min 3 characters)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    GigTextField(
                      controller: _emailController,
                      label: 'Email Address',
                      hint: 'you@domain.com',
                      prefixIcon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v == null || !v.contains('@')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    GigTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Minimum 6 characters',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: _obscurePassword,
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
                      validator: (v) {
                        if (v == null || v.trim().length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'YOUR SOUND PALETTE',
                      style: AppTypography.labelCaps.copyWith(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: genreChoices.map((genre) {
                        final selected = _selectedGenres.contains(genre);
                        return GigFilterChip(
                          label: genre,
                          selected: selected,
                          onTap: () {
                            setState(() {
                              if (selected && _selectedGenres.length > 1) {
                                _selectedGenres.remove(genre);
                              } else {
                                _selectedGenres.add(genre);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                    GigPrimaryButton(
                      label: 'Create GigLog Account',
                      icon: Icons.auto_awesome_rounded,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Text(
                          'Already have an account? Sign in',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.violetMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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
