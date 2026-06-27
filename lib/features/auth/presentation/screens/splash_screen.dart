import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import 'login_screen.dart';
import '../../../../core/navigation/main_nav_shell.dart';

/// Screen 1 in the design: dark navy background, the magnifying-glass /
/// pin "Voyago" logo fading + scaling in, with a 3-dot onboarding
/// indicator underneath. Holds for [AppDurations.splashMinDisplay] so the
/// brand moment never gets skipped even on a fast/cached session check.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  late final DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _scale = Tween<double>(begin: 0.7, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Ensures the splash brand moment is visible for at least
  /// [AppDurations.splashMinDisplay], even if the session check resolves
  /// (almost) instantly — then routes to Home or Login.
  Future<void> _navigateAfterMinDisplay(AuthState state) async {
    final elapsed = DateTime.now().difference(_startedAt);
    final remaining = AppDurations.splashMinDisplay - elapsed;
    if (remaining > Duration.zero) {
      await Future.delayed(remaining);
    }
    if (!mounted) return;

    if (state is AuthAuthenticated) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavShell()),
      );
    } else if (state is AuthUnauthenticated) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated || state is AuthUnauthenticated) {
            _navigateAfterMinDisplay(state);
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.splashGradient),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                          alignment: Alignment.center,
                          child: Image.asset(
                            AppAssets.logo,
                            width: 64,
                            height: 64,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text('Voyago', style: AppTextStyles.brandTitle),
                        const SizedBox(height: 6),
                        Text(
                          'EXPLORE THE WORLD',
                          style: AppTextStyles.brandTagline.copyWith(
                            fontFamily: GoogleFonts.poppins().fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 4),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => Opacity(
                    opacity: _controller.value,
                    child: SmoothPageIndicator(
                      controller: PageController(),
                      count: 3,
                      effect: ExpandingDotsEffect(
                        activeDotColor: AppColors.accentSky,
                        dotColor: Colors.white.withOpacity(0.25),
                        dotHeight: 6,
                        dotWidth: 6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('BRANDING', style: AppTextStyles.caption.copyWith(color: AppColors.textOnDarkMuted)),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
