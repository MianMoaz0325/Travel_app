import 'package:equatable/equatable.dart';
import '../../data/models/booking_model.dart';

abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class BookingSubmitting extends BookingState {
  const BookingSubmitting();
}

class BookingConfirmed extends BookingState {
  const BookingConfirmed(this.booking);
  final BookingModel booking;

  @override
  List<Object?> get props => [booking];
}

class BookingFailure extends BookingState {
  const BookingFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
