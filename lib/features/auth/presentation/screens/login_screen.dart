import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/social_login_button.dart';
import '../../../../core/navigation/main_nav_shell.dart';
import 'signup_screen.dart';

/// Screen 2: "Welcome back" login form. Validates locally, then dispatches
/// [AuthLoginRequested] and reacts to [AuthBloc] state for loading /
/// error / success — the screen itself holds zero business logic.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            AuthLoginRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MainNavShell()),
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Icon(Icons.flight_takeoff_rounded, color: AppColors.primaryBlue, size: 22),
                        const SizedBox(width: 8),
                        Text('Voyago', style: AppTextStyles.h4),
                      ],
                    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.2, end: 0),

                    const SizedBox(height: 36),
                    Text('Welcome back 👋', style: AppTextStyles.h1)
                        .animate()
                        .fadeIn(delay: 100.ms, duration: 400.ms)
                        .slideX(begin: -0.05, end: 0),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in to continue exploring the world',
                      style: AppTextStyles.bodyMedium,
                    ).animate().fadeIn(delay: 180.ms, duration: 400.ms),

                    const SizedBox(height: 32),

                    CustomTextField(
                      label: 'Email',
                      hint: 'you@example.com',
                      controller: _emailController,
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ).animate().fadeIn(delay: 250.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 18),

                    CustomTextField(
                      label: 'Password',
                      hint: '••••••••',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      prefixIcon: Icons.lock_outline_rounded,
                      suffixIcon: _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      onSuffixTap: () => setState(() => _obscurePassword = !_obscurePassword),
                      validator: Validators.password,
                    ).animate().fadeIn(delay: 320.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: Text(
                          'Forgot password?',
                          style: AppTextStyles.label.copyWith(color: AppColors.primaryBlue),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    PrimaryButton(
                      label: 'Log In',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ).animate().fadeIn(delay: 420.ms, duration: 400.ms).slideY(begin: 0.15, end: 0),

                    const SizedBox(height: 28),

                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or continue with', style: AppTextStyles.caption),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        SocialLoginButton(
                          label: 'Google',
                          icon: Icons.g_mobiledata_rounded,
                          onTap: isLoading
                              ? () {}
                              : () => context.read<AuthBloc>().add(const AuthGoogleSignInRequested()),
                        ),
                        const SizedBox(width: 14),
                        SocialLoginButton(
                          label: 'Apple',
                          icon: Icons.apple_rounded,
                          onTap: isLoading
                              ? () {}
                              : () => context.read<AuthBloc>().add(const AuthAppleSignInRequested()),
                        ),
                      ],
                    ).animate().fadeIn(delay: 480.ms, duration: 400.ms),

                    const SizedBox(height: 28),

                    Center(
                      child: Wrap(
                        children: [
                          Text("Don't have an account? ", style: AppTextStyles.bodyMedium),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const SignUpScreen()),
                            ),
                            child: Text(
                              'Sign Up',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primaryBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
