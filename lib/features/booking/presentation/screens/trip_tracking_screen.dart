import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/booking_model.dart';

/// Reached from "Track My Trip" on the Booking Confirmation screen.
/// Shows a live days-until-departure countdown plus a visual timeline of
/// trip stages, so confirming a booking always leads somewhere instead of
/// a dead button.
class TripTrackingScreen extends StatefulWidget {
  const TripTrackingScreen({super.key, required this.booking});

  final BookingModel booking;

  @override
  State<TripTrackingScreen> createState() => _TripTrackingScreenState();
}

enum _TripStage { confirmed, preparing, packingTime, departureDay, inProgress, completed }

class _TripTrackingScreenState extends State<TripTrackingScreen> {
  late int _daysRemaining;
  late _TripStage _stage;

  @override
  void initState() {
    super.initState();
    _computeStage();
  }

  void _computeStage() {
    final now = DateTime.now();
    final departure = widget.booking.departureDate;
    final tripLengthDays = 7; // fallback length used only to flag "completed"
    final endDate = departure.add(Duration(days: tripLengthDays));

    _daysRemaining = departure.difference(DateTime(now.year, now.month, now.day)).inDays;

    if (now.isAfter(endDate)) {
      _stage = _TripStage.completed;
    } else if (now.isAfter(departure) || _daysRemaining <= 0) {
      _stage = _TripStage.inProgress;
    } else if (_daysRemaining <= 1) {
      _stage = _TripStage.departureDay;
    } else if (_daysRemaining <= 7) {
      _stage = _TripStage.packingTime;
    } else if (_daysRemaining <= 30) {
      _stage = _TripStage.preparing;
    } else {
      _stage = _TripStage.confirmed;
    }
  }

  static const _stages = [
    (_TripStage.confirmed, Icons.check_circle_outline_rounded, 'Booking confirmed', 'You\'re officially going!'),
    (_TripStage.preparing, Icons.flight_takeoff_rounded, 'Trip being prepared', 'Your itinerary is being finalized'),
    (_TripStage.packingTime, Icons.luggage_outlined, 'Time to pack', 'Departure is just around the corner'),
    (_TripStage.departureDay, Icons.flight_rounded, 'Departure day', 'Have an amazing trip!'),
    (_TripStage.inProgress, Icons.explore_outlined, 'Adventure in progress', 'Enjoy every moment'),
    (_TripStage.completed, Icons.emoji_events_outlined, 'Trip completed', 'Hope it was unforgettable'),
  ];

  int get _currentIndex => _stages.indexWhere((s) => s.$1 == _stage);

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Track My Trip'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Destination header card -------------------------------------
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: booking.destinationImageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(height: 160, color: AppColors.surfaceMuted),
                ),
                Container(
                  height: 160,
                  decoration: const BoxDecoration(gradient: AppColors.cardOverlayGradient),
                ),
                Positioned(
                  left: 16,
                  bottom: 14,
                  right: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.destinationTitle,
                        style: AppTextStyles.h3.copyWith(color: Colors.white),
                      ),
                      Text(
                        booking.destinationLocation,
                        style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 22),

          // Countdown ----------------------------------------------------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 22),
            decoration: BoxDecoration(
              gradient: AppColors.splashGradient,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Column(
              children: [
                Text(
                  _daysRemaining > 0 ? '$_daysRemaining' : (_daysRemaining == 0 ? 'Today' : '0'),
                  style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 44),
                ),
                const SizedBox(height: 4),
                Text(
                  _daysRemaining > 0
                      ? (_daysRemaining == 1 ? 'day to go' : 'days to go')
                      : (_daysRemaining == 0 ? 'Departure day is here ✈️' : 'You\'re on your way'),
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textOnDarkMuted),
                ),
                const SizedBox(height: 10),
                Text(
                  'Departing ${DateFormat('EEEE, dd MMM yyyy').format(booking.departureDate)}',
                  style: AppTextStyles.label.copyWith(color: AppColors.accentSky),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 350.ms).scaleXY(begin: 0.97, end: 1),

          const SizedBox(height: 28),

          Text('Trip status', style: AppTextStyles.h4),
          const SizedBox(height: 16),

          // Timeline -------------------------------------------------
          ...List.generate(_stages.length, (index) {
            final stageData = _stages[index];
            final isDone = index < _currentIndex;
            final isCurrent = index == _currentIndex;
            final isLast = index == _stages.length - 1;

            final color = isDone || isCurrent ? AppColors.primaryBlue : AppColors.divider;
            final iconColor = isDone || isCurrent ? Colors.white : AppColors.textMuted;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isDone
                              ? AppColors.primaryBlue
                              : (isCurrent ? AppColors.primaryBlue : AppColors.surfaceMuted),
                          shape: BoxShape.circle,
                          border: isCurrent
                              ? Border.all(color: AppColors.accentSky, width: 3)
                              : null,
                        ),
                        child: Icon(
                          isDone ? Icons.check_rounded : stageData.$2,
                          size: 18,
                          color: isDone || isCurrent ? Colors.white : AppColors.textMuted,
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: isDone ? AppColors.primaryBlue : AppColors.divider,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24, top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stageData.$3,
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                              color: isDone || isCurrent ? AppColors.textPrimary : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(stageData.$4, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: (150 + index * 70).ms).slideX(begin: 0.05, end: 0);
          }),

          const SizedBox(height: 8),

          // Trip details recap ------------------------------------------
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Column(
              children: [
                _DetailRow(label: 'Traveler', value: booking.fullName),
                const Divider(height: 18),
                _DetailRow(label: 'Travelers', value: '${booking.travelers}'),
                const Divider(height: 18),
                _DetailRow(label: 'Total paid', value: '\$${booking.totalPrice.toStringAsFixed(0)}'),
                const Divider(height: 18),
                _DetailRow(label: 'Booking ID', value: booking.id.replaceFirst('booking_', '#')),
              ],
            ),
          ).animate().fadeIn(delay: 700.ms, duration: 300.ms),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Text(value, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }
}
