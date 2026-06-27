import 'package:equatable/equatable.dart';

abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();
  @override
  List<Object?> get props => [];
}

class FavoritesLoadRequested extends FavoritesEvent {
  const FavoritesLoadRequested();
}

class FavoriteToggled extends FavoritesEvent {
  const FavoriteToggled(this.destinationId);
  final String destinationId;

  @override
  List<Object?> get props => [destinationId];
}
