import 'package:equatable/equatable.dart';

/// A browsable destination shown under "Popular Destinations"
/// (e.g. Bali Paradise Escape, Santorini Blue Dream).
class DestinationModel extends Equatable {
  const DestinationModel({
    required this.id,
    required this.title,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.tripCount,
    required this.pricePerPerson,
    this.galleryUrls = const [],
    this.description,
    this.durationDays,
    this.durationNights,
    this.category = 'Island',
  });

  final String id;
  final String title;
  final String location;
  final String imageUrl;
  final double rating;
  final int tripCount;
  final int pricePerPerson;
  final List<String> galleryUrls;
  final String? description;
  final int? durationDays;
  final int? durationNights;
  final String category;

  @override
  List<Object?> get props => [
        id,
        title,
        location,
        imageUrl,
        rating,
        tripCount,
        pricePerPerson,
        galleryUrls,
        description,
        durationDays,
        durationNights,
        category,
      ];
}