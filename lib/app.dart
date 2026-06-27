import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'core/config/app_config.dart';

import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/splash_screen.dart';

import 'features/home/data/repositories/home_repository.dart';
import 'features/home/presentation/bloc/home_bloc.dart';

import 'features/booking/data/repositories/booking_repository.dart';
import 'features/booking/data/repositories/firebase_booking_repository.dart';
import 'features/booking/presentation/bloc/booking_bloc.dart';

import 'features/favorites/data/repositories/favorites_repository.dart';
import 'features/favorites/presentation/bloc/favorites_bloc.dart';

/// Root widget. This is the ONE place that knows about concrete
/// repository implementations and wires them into BLoCs via
/// [RepositoryProvider] + [MultiBlocProvider].
///
/// No screen or widget anywhere else in the app ever instantiates a
/// repository or a BLoC directly — they only `context.read<XBloc>()`.
/// That single seam is what makes swapping mock data for Firebase (or
/// any other backend) a one-file change.
///
/// [AppConfig.useFirebase] picks between the real Firebase-backed
/// repositories and the in-memory mocks — see app_config.dart.
class VoyagoApp extends StatelessWidget {
  const VoyagoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthRepository authRepository =
        AppConfig.useFirebase ? FirebaseAuthRepository() : FirebaseAuthRepository();
    final BookingRepository bookingRepository =
        AppConfig.useFirebase ? FirebaseBookingRepository() : MockBookingRepository();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => authRepository),
        RepositoryProvider<HomeRepository>(create: (_) => MockHomeRepository()),
        RepositoryProvider<BookingRepository>(create: (_) => bookingRepository),
        RepositoryProvider<FavoritesRepository>(create: (_) => LocalFavoritesRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(authRepository: context.read<AuthRepository>()),
          ),
          BlocProvider<HomeBloc>(
            create: (context) => HomeBloc(homeRepository: context.read<HomeRepository>()),
          ),
          BlocProvider<BookingBloc>(
            create: (context) => BookingBloc(bookingRepository: context.read<BookingRepository>()),
          ),
          BlocProvider<FavoritesBloc>(
            create: (context) => FavoritesBloc(favoritesRepository: context.read<FavoritesRepository>()),
          ),
        ],
        child: MaterialApp(
          title: 'Voyago',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
