import 'package:equatable/equatable.dart';

/// Captures everything from the Booking Request form (screen 5) needed
/// to create a confirmed booking (screen 6).
class BookingModel extends Equatable {
  const BookingModel({
    required this.id,
    required this.destinationId,
    required this.destinationTitle,
    required this.destinationLocation,
    required this.destinationImageUrl,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.departureDate,
    required this.travelers,
    required this.totalPrice,
    this.status = BookingStatus.pending,
  });

  final String id;
  final String destinationId;
  final String destinationTitle;
  final String destinationLocation;
  final String destinationImageUrl;
  final String fullName;
  final String email;
  final String phoneNumber;
  final DateTime departureDate;
  final int travelers;
  final double totalPrice;
  final BookingStatus status;

  BookingModel copyWith({BookingStatus? status}) {
    return BookingModel(
      id: id,
      destinationId: destinationId,
      destinationTitle: destinationTitle,
      destinationLocation: destinationLocation,
      destinationImageUrl: destinationImageUrl,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      departureDate: departureDate,
      travelers: travelers,
      totalPrice: totalPrice,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        destinationId,
        fullName,
        email,
        phoneNumber,
        departureDate,
        travelers,
        totalPrice,
        status,
      ];
}

enum BookingStatus { pending, confirmed, failed }
