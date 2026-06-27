import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../../../home/presentation/widgets/destination_card.dart';
import '../../../booking/presentation/screens/destination_detail_screen.dart';
import '../bloc/favorites_bloc.dart';
import '../bloc/favorites_state.dart';

/// "Saved" tab — every destination the traveler tapped the heart icon on.
/// Cross-references [FavoritesBloc] (just IDs) against whatever
/// [HomeBloc] already has loaded, so it needs no separate network call.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Saved')),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, homeState) {
          if (homeState is! HomeLoaded) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue));
          }

          return BlocBuilder<FavoritesBloc, FavoritesState>(
            builder: (context, favState) {
              final saved = homeState.destinations
                  .where((d) => favState.isFavorite(d.id))
                  .toList();

              if (saved.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.favorite_border_rounded, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 14),
                        Text('No saved destinations yet', style: AppTextStyles.h4, textAlign: TextAlign.center),
                        const SizedBox(height: 6),
                        Text(
                          'Tap the heart on any destination to save it here for later.',
                          style: AppTextStyles.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.82,
                ),
                itemCount: saved.length,
                itemBuilder: (context, index) {
                  final destination = saved[index];
                  return DestinationCard(
                    destination: destination,
                    width: double.infinity,
                    showRightMargin: false,
                    onTap: () => Navigator.of(context).push(
                      buildSlideUpRoute(DestinationDetailScreen(destination: destination)),
                    ),
                  ).animate().fadeIn(delay: (index * 60).ms);
                },
              );
            },
          );
        },
      ),
    );
  }
}
