import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/navigation/main_nav_shell.dart';
import '../../data/models/booking_model.dart';
import 'trip_tracking_screen.dart';

/// Screen 6: "You're all set!" — a bouncy animated green checkmark,
/// confirmation copy, a trip summary row (Departure / Travelers / Total),
/// then "Track My Trip" + "Back to Home".
class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({super.key, required this.booking});

  final BookingModel booking;

  @override
  State<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _checkController;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _checkController.forward();
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Animated success badge --------------------------------
              ScaleTransition(
                scale: CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 56),
                ),
              ),

              const SizedBox(height: 28),

              Text('You\'re all set!', style: AppTextStyles.h1, textAlign: TextAlign.center)
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 10),

              Text(
                'Your adventure to ${booking.destinationLocation} is confirmed.',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

              const SizedBox(height: 32),

              // Trip summary card -----------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: Row(
                  children: [
                    _SummaryStat(
                      icon: Icons.calendar_today_outlined,
                      label: 'Departure',
                      value: DateFormat('dd MMM').format(booking.departureDate),
                    ),
                    _verticalDivider(),
                    _SummaryStat(
                      icon: Icons.people_outline_rounded,
                      label: 'Travelers',
                      value: '${booking.travelers}',
                    ),
                    _verticalDivider(),
                    _SummaryStat(
                      icon: Icons.payments_outlined,
                      label: 'Total',
                      value: '\$${booking.totalPrice.toStringAsFixed(0)}',
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),

              const Spacer(flex: 3),

              PrimaryButton(
                label: 'Track My Trip',
                icon: Icons.map_outlined,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TripTrackingScreen(booking: booking)),
                ),
              ).animate().fadeIn(delay: 600.ms, duration: 400.ms),

              const SizedBox(height: 14),

              TextButton(
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainNavShell()),
                  (route) => false,
                ),
                child: Text(
                  'Back to Home',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ).animate().fadeIn(delay: 680.ms, duration: 400.ms),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _verticalDivider() => Container(width: 1, height: 36, color: AppColors.divider);
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryBlue),
          const SizedBox(height: 6),
          Text(value, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
