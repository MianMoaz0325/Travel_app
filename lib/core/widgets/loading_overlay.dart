import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Full-screen, non-blocking-looking loading veil used while a BLoC is
/// mid-request (e.g. submitting a booking). Wrap any screen's body:
///
/// ```dart
/// LoadingOverlay(
///   isLoading: state is BookingLoading,
///   child: BookingForm(),
/// )
/// ```
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, required this.isLoading, required this.child});

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isLoading ? 1 : 0,
          child: IgnorePointer(
            ignoring: !isLoading,
            child: Container(
              color: Colors.white.withOpacity(0.6),
              alignment: Alignment.center,
              child: const CircularProgressIndicator(
                color: AppColors.primaryBlue,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom [PageRouteBuilder] that fades + slides the next screen up from
/// the bottom — used for Home -> Destination Detail -> Booking Request ->
/// Booking Confirmation so the flow feels like one continuous journey
/// instead of jarring default Material pushes.
Route<T> buildSlideUpRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
