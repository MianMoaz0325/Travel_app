import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/screens/login_screen.dart';

/// "Profile" tab — current traveler's info (from [AuthBloc]) plus a
/// settings-style menu and Logout, which routes back to [LoginScreen]
/// via the same [AuthBloc] -> [AuthUnauthenticated] flow used everywhere
/// else in the app.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onNavigateToTab});

  /// Lets menu items like "My Trips" / "Saved Destinations" jump to the
  /// matching bottom-nav tab. Supplied by [MainNavShell]; safe to leave
  /// null if this screen is ever used standalone.
  final void Function(int tabIndex)? onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profile')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          }
        },
        builder: (context, state) {
          final user = state is AuthAuthenticated ? state.user : null;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: AppColors.primaryNavy,
                      child: Text(
                        (user?.fullName.isNotEmpty == true ? user!.fullName[0] : 'V').toUpperCase(),
                        style: AppTextStyles.h1.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(user?.fullName ?? 'Traveler', style: AppTextStyles.h3),
                    const SizedBox(height: 2),
                    Text(user?.email ?? '', style: AppTextStyles.bodyMedium),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),

              const SizedBox(height: 32),

              _ProfileMenuTile(
                icon: Icons.card_travel_outlined,
                label: 'My Trips',
                onTap: () => onNavigateToTab?.call(2),
              ),
              _ProfileMenuTile(
                icon: Icons.favorite_border_rounded,
                label: 'Saved Destinations',
                onTap: () => onNavigateToTab?.call(1),
              ),
              _ProfileMenuTile(icon: Icons.notifications_none_rounded, label: 'Notifications', onTap: () {}),
              _ProfileMenuTile(icon: Icons.payment_outlined, label: 'Payment Methods', onTap: () {}),
              _ProfileMenuTile(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () {}),
              _ProfileMenuTile(icon: Icons.info_outline_rounded, label: 'About Voyago', onTap: () {}),

              const SizedBox(height: 18),

              OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                label: Text('Log Out', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.errorLight)),
              ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
            ],
          );
        },
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
        title: const Text('Log out?'),
        content: const Text('You can always log back in with the same account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            child: Text('Log Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.primaryBlue),
                const SizedBox(width: 14),
                Expanded(child: Text(label, style: AppTextStyles.bodyLarge)),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
