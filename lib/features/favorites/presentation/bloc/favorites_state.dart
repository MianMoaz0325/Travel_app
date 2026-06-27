import 'package:equatable/equatable.dart';

class FavoritesState extends Equatable {
  const FavoritesState({this.favoriteIds = const {}});

  final Set<String> favoriteIds;

  bool isFavorite(String destinationId) => favoriteIds.contains(destinationId);

  FavoritesState copyWith({Set<String>? favoriteIds}) {
    return FavoritesState(favoriteIds: favoriteIds ?? this.favoriteIds);
  }

  @override
  List<Object?> get props => [favoriteIds];
}
