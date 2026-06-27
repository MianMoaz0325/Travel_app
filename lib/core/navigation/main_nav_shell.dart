import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/favorites/presentation/bloc/favorites_bloc.dart';
import '../../features/favorites/presentation/bloc/favorites_event.dart';
import '../../features/favorites/presentation/screens/saved_screen.dart';
import '../../features/booking/presentation/screens/my_trips_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

/// Post-login shell of the app: a [BottomNavigationBar] with four tabs —
/// Home, Saved, My Trips, Profile — exactly what a "real" travel app
/// needs beyond the single linear booking flow from the original design.
///
/// Each tab is kept alive via [IndexedStack] so switching tabs never
/// re-triggers each screen's initial network/Firestore call.
class MainNavShell extends StatefulWidget {
  const MainNavShell({super.key});

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  int _currentIndex = 0;

  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  void initState() {
    super.initState();
    context.read<FavoritesBloc>().add(const FavoritesLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onProfileTap: () => _goToTab(3)),
      const SavedScreen(),
      const MyTripsScreen(),
      ProfileScreen(onNavigateToTab: _goToTab),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _goToTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: AppColors.textMuted,
          selectedLabelStyle: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700),
          unselectedLabelStyle: AppTextStyles.caption,
          showUnselectedLabels: true,
          elevation: 12,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore_rounded), label: 'Explore'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_border_rounded), activeIcon: Icon(Icons.favorite_rounded), label: 'Saved'),
            BottomNavigationBarItem(icon: Icon(Icons.card_travel_outlined), activeIcon: Icon(Icons.card_travel_rounded), label: 'My Trips'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
