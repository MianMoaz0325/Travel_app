import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';
import 'trip_tracking_screen.dart';

/// "My Trips" tab — every booking the signed-in traveler has made,
/// pulled straight from [BookingRepository.fetchUserBookings] (Firestore
/// in production, in-memory in mock mode). Tapping a trip opens the same
/// [TripTrackingScreen] used right after booking.
class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  late Future<List<BookingModel>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = context.read<BookingRepository>().fetchUserBookings();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Trips')),
      body: RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: _refresh,
        child: FutureBuilder<List<BookingModel>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue));
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text('Could not load your trips.', style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 12),
                        TextButton(onPressed: _refresh, child: const Text('Retry')),
                      ],
                    ),
                  ),
                ],
              );
            }

            final bookings = snapshot.data ?? [];

            if (bookings.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 100),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          const Icon(Icons.card_travel_outlined, size: 48, color: AppColors.textMuted),
                          const SizedBox(height: 14),
                          Text('No trips booked yet', style: AppTextStyles.h4, textAlign: TextAlign.center),
                          const SizedBox(height: 6),
                          Text(
                            'Once you book a destination, it\'ll show up here so you can track it.',
                            style: AppTextStyles.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                final isUpcoming = booking.departureDate.isAfter(DateTime.now());

                return GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TripTrackingScreen(booking: booking)),
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      boxShadow: [AppColors.softShadow(opacity: 0.06)],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(AppRadii.lg)),
                          child: CachedNetworkImage(
                            imageUrl: booking.destinationImageUrl,
                            width: 92,
                            height: 92,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        booking.destinationTitle,
                                        style: AppTextStyles.h4,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isUpcoming ? AppColors.successLight : AppColors.chipBackground,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        isUpcoming ? 'Upcoming' : 'Completed',
                                        style: AppTextStyles.caption.copyWith(
                                          color: isUpcoming ? AppColors.success : AppColors.textMuted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(booking.destinationLocation, style: AppTextStyles.bodySmall),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textMuted),
                                    const SizedBox(width: 4),
                                    Text(
                                      DateFormat('dd MMM yyyy').format(booking.departureDate),
                                      style: AppTextStyles.caption,
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.people_outline_rounded, size: 13, color: AppColors.textMuted),
                                    const SizedBox(width: 4),
                                    Text('${booking.travelers}', style: AppTextStyles.caption),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: (index * 70).ms).slideY(begin: 0.05, end: 0);
              },
            );
          },
        ),
      ),
    );
  }
}
