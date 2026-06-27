import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/favorites_repository.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc({required FavoritesRepository favoritesRepository})
      : _favoritesRepository = favoritesRepository,
        super(const FavoritesState()) {
    on<FavoritesLoadRequested>(_onLoadRequested);
    on<FavoriteToggled>(_onToggled);
  }

  final FavoritesRepository _favoritesRepository;

  Future<void> _onLoadRequested(
    FavoritesLoadRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    final ids = await _favoritesRepository.getFavoriteIds();
    emit(state.copyWith(favoriteIds: ids));
  }

  Future<void> _onToggled(
    FavoriteToggled event,
    Emitter<FavoritesState> emit,
  ) async {
    // Optimistic UI update first, then persist.
    final updated = Set<String>.from(state.favoriteIds);
    if (updated.contains(event.destinationId)) {
      updated.remove(event.destinationId);
    } else {
      updated.add(event.destinationId);
    }
    emit(state.copyWith(favoriteIds: updated));
    await _favoritesRepository.toggleFavorite(event.destinationId);
  }
}
