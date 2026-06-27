import 'package:equatable/equatable.dart';
import '../../../home/data/models/destination_model.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

class BookingFormSubmitted extends BookingEvent {
  const BookingFormSubmitted({
    required this.destination,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.departureDate,
    required this.travelers,
    
  });

  final DestinationModel destination;
  final String fullName;
  final String email;
  final String phoneNumber;
  final DateTime departureDate;
  final int travelers;

  @override
  List<Object?> get props => [destination, fullName, email, phoneNumber, departureDate, travelers];
}

class BookingReset extends BookingEvent {
  const BookingReset();
}
