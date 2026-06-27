import 'package:equatable/equatable.dart';

/// A bookable trip package shown under "All Packages"
/// (e.g. Bali Paradise Escape with a rating + trips badge).
class PackageModel extends Equatable {
  const PackageModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.pricePerPerson,
  });

  final String id;
  final String title;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final double pricePerPerson;

  @override
  List<Object?> get props => [id, title, imageUrl, rating, reviewCount, pricePerPerson];
}
