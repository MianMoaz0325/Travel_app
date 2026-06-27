import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeDataRequested extends HomeEvent {
  const HomeDataRequested();
}

class HomeCategorySelected extends HomeEvent {
  const HomeCategorySelected(this.category);
  final String category;

  @override
  List<Object?> get props => [category];
}

/// Dispatched on every keystroke in the Home search field. Filtering
/// itself happens in [HomeLoaded.filteredDestinations] /
/// [HomeLoaded.filteredPackages] — the BLoC just stores the query.
class HomeSearchQueryChanged extends HomeEvent {
  const HomeSearchQueryChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}
