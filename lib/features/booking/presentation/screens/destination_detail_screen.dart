import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../../favorites/presentation/bloc/favorites_event.dart';
import '../../../favorites/presentation/bloc/favorites_state.dart';
import '../../../home/data/models/destination_model.dart';
import '../widgets/info_chip.dart';
import '../widgets/gallery_thumbnail.dart';
import 'booking_request_screen.dart';

/// Screen 4: full destination detail — Hero-animated cover image, title +
/// rating, stat chips, an overview paragraph, a gallery rail, and a sticky
/// bottom bar with price + "Book Now" that pushes BookingRequestScreen.
class DestinationDetailScreen extends StatelessWidget {
  const DestinationDetailScreen({super.key, required this.destination});

  final DestinationModel destination;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: AppColors.surface,
                leading: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _CircleIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: BlocBuilder<FavoritesBloc, FavoritesState>(
                      buildWhen: (prev, curr) =>
                          prev.isFavorite(destination.id) != curr.isFavorite(destination.id),
                      builder: (context, state) {
                        final isFavorite = state.isFavorite(destination.id);
                        return _CircleIconButton(
                          icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          iconColor: isFavorite ? AppColors.error : AppColors.textPrimary,
                          onTap: () =>
                              context.read<FavoritesBloc>().add(FavoriteToggled(destination.id)),
                        );
                      },
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'destination_image_${destination.id}',
                    child: CachedNetworkImage(
                      imageUrl: destination.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: AppColors.surfaceMuted),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(destination.title, style: AppTextStyles.h2),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textMuted),
                                    const SizedBox(width: 4),
                                    Text(destination.location, style: AppTextStyles.bodyMedium),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.successLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, color: AppColors.star, size: 16),
                                const SizedBox(width: 3),
                                Text(
                                  destination.rating.toStringAsFixed(1),
                                  style: AppTextStyles.label.copyWith(color: AppColors.success, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          InfoChip(
                            icon: Icons.calendar_today_outlined,
                            value: '${destination.durationDays ?? 4}D / ${destination.durationNights ?? 5}N',
                            label: 'Duration',
                          ),
                          const SizedBox(width: 10),
                          InfoChip(icon: Icons.terrain_rounded, value: destination.category, label: 'Type'),
                          const SizedBox(width: 10),
                          InfoChip(
                            icon: Icons.people_outline_rounded,
                            value: '${destination.tripCount}',
                            label: 'Travelers',
                          ),
                        ],
                      ).animate().fadeIn(delay: 100.ms, duration: 300.ms).slideY(begin: 0.08, end: 0),

                      const SizedBox(height: 26),

                      Text('Overview', style: AppTextStyles.h4),
                      const SizedBox(height: 10),
                      Text(
                        destination.description ??
                            'Experience the most convenient island in the region. Stay in a '
                                'cove-style suite overlooking the caldera, sip local wines, and '
                                'watch the world-famous sunset paint the sky.',
                        style: AppTextStyles.bodyMedium.copyWith(height: 1.6),
                      ).animate().fadeIn(delay: 160.ms, duration: 300.ms),

                      const SizedBox(height: 26),

                      Text('Gallery', style: AppTextStyles.h4),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 88,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: (destination.galleryUrls.isNotEmpty
                                  ? destination.galleryUrls
                                  : [destination.imageUrl, destination.imageUrl, destination.imageUrl])
                              .map((url) => GalleryThumbnail(imageUrl: url))
                              .toList(),
                        ),
                      ).animate().fadeIn(delay: 220.ms, duration: 300.ms),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky bottom price + Book Now bar -------------------------
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [AppColors.softShadow(opacity: 0.08)],
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('From / person', style: AppTextStyles.caption),
                      Text('\$${destination.pricePerPerson.toStringAsFixed(0)}', style: AppTextStyles.h3),
                    ],
                  ),
                  const Spacer(),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        buildSlideUpRoute(BookingRequestScreen(destination: destination)),
                      ),
                      icon: const Icon(Icons.calendar_month_rounded, size: 18),
                      label: const Text('Book Now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap, this.iconColor});
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [AppColors.softShadow(opacity: 0.1)],
        ),
        child: Icon(icon, size: 18, color: iconColor ?? AppColors.textPrimary),
      ),
    );
  }
}
