import 'package:equatable/equatable.dart';
import '../../data/models/destination_model.dart';
import '../../data/models/package_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.destinations,
    required this.packages,
    this.selectedCategory = 'All',
    this.searchQuery = '',
  });

  final List<DestinationModel> destinations;
  final List<PackageModel> packages;
  final String selectedCategory;
  final String searchQuery;

  bool get isSearching => searchQuery.trim().isNotEmpty;

  /// Popular Destinations rail: filtered by category chip AND search text
  /// (matches title or location, case-insensitive).
  List<DestinationModel> get filteredDestinations {
    Iterable<DestinationModel> result = destinations;
    if (selectedCategory != 'All') {
      result = result.where((d) => d.category == selectedCategory);
    }
    final query = searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where(
        (d) => d.title.toLowerCase().contains(query) || d.location.toLowerCase().contains(query),
      );
    }
    return result.toList();
  }

  /// All Packages list: filtered by the same search text (title match).
  List<PackageModel> get filteredPackages {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return packages;
    return packages.where((p) => p.title.toLowerCase().contains(query)).toList();
  }

  HomeLoaded copyWith({
    List<DestinationModel>? destinations,
    List<PackageModel>? packages,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return HomeLoaded(
      destinations: destinations ?? this.destinations,
      packages: packages ?? this.packages,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [destinations, packages, selectedCategory, searchQuery];
}

class HomeError extends HomeState {
  const HomeError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
