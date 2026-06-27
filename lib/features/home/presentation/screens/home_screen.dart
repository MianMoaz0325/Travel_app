import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/category_chip.dart';
import '../widgets/destination_card.dart';
import '../widgets/package_card.dart';
import '../widgets/section_header.dart';
import '../../../booking/presentation/screens/destination_detail_screen.dart';

/// Screen 3: the main hub. "Hello, Traveler", search, category filters, a
/// promo banner, a horizontal "Popular Destinations" rail, and a vertical
/// "All Packages" list — exactly the structure of the source design.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onProfileTap});

  /// Lets the avatar in the greeting row jump to the Profile tab when
  /// this screen is hosted inside [MainNavShell]. Safe to leave null.
  final VoidCallback? onProfileTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['All', 'Beach', 'Island', 'City', 'More'];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeDataRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) return const _HomeShimmer();
            if (state is HomeError) return _HomeErrorView(message: state.message);
            if (state is HomeLoaded) {
              return _HomeContent(
                state: state,
                categories: _categories,
                searchController: _searchController,
                onProfileTap: widget.onProfileTap,
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.state,
    required this.categories,
    required this.searchController,
    this.onProfileTap,
  });

  final HomeLoaded state;
  final List<String> categories;
  final TextEditingController searchController;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: () async => context.read<HomeBloc>().add(const HomeDataRequested()),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // Greeting row -----------------------------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onProfileTap,
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.surfaceMuted,
                      child: Icon(Icons.person_outline_rounded, color: AppColors.primaryNavy),
                    ),
                    const SizedBox(width: 12),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, authState) {
                        final firstName = authState is AuthAuthenticated
                            ? authState.user.fullName.split(' ').first
                            : 'Traveler';
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hello, $firstName 👋', style: AppTextStyles.bodyMedium),
                            Text('Where to next?', style: AppTextStyles.h3),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),

          const SizedBox(height: 22),

          // Search bar — real, functional TextField wired to HomeBloc -----
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.md),
              boxShadow: [AppColors.softShadow(opacity: 0.05)],
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                const Icon(Icons.search_rounded, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) =>
                        context.read<HomeBloc>().add(HomeSearchQueryChanged(value)),
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: 'Search destinations, countries...',
                      hintStyle: AppTextStyles.bodyMedium,
                    ),
                  ),
                ),
                if (state.isSearching)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                    onPressed: () {
                      searchController.clear();
                      context.read<HomeBloc>().add(const HomeSearchQueryChanged(''));
                    },
                  )
                else
                  Container(
                    width: 34,
                    height: 34,
                    margin: const EdgeInsets.only(right: 0),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                  ),
                const SizedBox(width: 8),
              ],
            ),
          ).animate().fadeIn(delay: 80.ms, duration: 300.ms),

          const SizedBox(height: 18),

          // Category chips -------------------------------------------------
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = categories[index];
                return CategoryChip(
                  label: category,
                  selected: state.selectedCategory == category,
                  onTap: () => context.read<HomeBloc>().add(HomeCategorySelected(category)),
                );
              },
            ),
          ).animate().fadeIn(delay: 140.ms, duration: 300.ms),

          const SizedBox(height: 20),

          // Promo banner — hidden while actively searching ----------------
          if (!state.isSearching) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.splashGradient,
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'The Trip Countdown is\nMy Favorite Part ✈️',
                          style: AppTextStyles.h4.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              'Watch the countdown',
                              style: AppTextStyles.label.copyWith(color: AppColors.accentSky),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward_rounded, color: AppColors.accentSky, size: 14),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.flight_rounded, color: Colors.white24, size: 46),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms, duration: 350.ms).scaleXY(begin: 0.97, end: 1),
            const SizedBox(height: 26),
          ],

          // Popular destinations / search results --------------------
          SectionHeader(
            title: state.isSearching ? 'Search Results' : 'Popular Destinations',
            actionLabel: state.isSearching ? null : 'See all',
            onActionTap: state.isSearching ? null : () {},
          ),
          const SizedBox(height: 14),
          if (state.filteredDestinations.isEmpty)
            _EmptyState(message: 'No destinations match "${state.searchQuery}"')
          else
            SizedBox(
              height: 190,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: state.filteredDestinations.length,
                itemBuilder: (context, index) {
                  final destination = state.filteredDestinations[index];
                  return DestinationCard(
                    destination: destination,
                    onTap: () => Navigator.of(context).push(
                      buildSlideUpRoute(DestinationDetailScreen(destination: destination)),
                    ),
                  ).animate().fadeIn(delay: (260 + index * 60).ms).slideX(begin: 0.08, end: 0);
                },
              ),
            ),

          const SizedBox(height: 28),

          // All packages -------------------------------------------------
          SectionHeader(title: 'All Packages'),
          const SizedBox(height: 14),
          if (state.filteredPackages.isEmpty)
            _EmptyState(message: 'No packages match "${state.searchQuery}"')
          else
            ...state.filteredPackages.asMap().entries.map((entry) {
              final index = entry.key;
              final package = entry.value;
              return PackageCard(
                package: package,
                onTap: () {
                  final match = state.destinations.where((d) => d.title == package.title);
                  final destination = match.isNotEmpty ? match.first : state.destinations.first;
                  Navigator.of(context).push(
                    buildSlideUpRoute(DestinationDetailScreen(destination: destination)),
                  );
                },
              ).animate().fadeIn(delay: (400 + index * 80).ms).slideY(begin: 0.06, end: 0);
            }),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Icon(Icons.travel_explore_outlined, size: 36, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(message, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}

class _HomeShimmer extends StatelessWidget {
  const _HomeShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceMuted,
      highlightColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 22, width: 160, color: Colors.white, margin: const EdgeInsets.only(bottom: 16)),
            Container(height: 52, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
            const SizedBox(height: 20),
            Row(
              children: List.generate(
                4,
                (i) => Container(
                  margin: const EdgeInsets.only(right: 10),
                  height: 36,
                  width: 70,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(height: 190, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22))),
          ],
        ),
      ),
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(message, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.read<HomeBloc>().add(const HomeDataRequested()),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
