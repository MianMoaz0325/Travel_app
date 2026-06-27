import 'dart:async';
import '../models/booking_model.dart';

class BookingException implements Exception {
  BookingException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class BookingRepository {
  /// Sends the booking request to the backend and returns it with
  /// [BookingStatus.confirmed] on success.
  Future<BookingModel> submitBooking(BookingModel booking);

  /// Used by "Track My Trip" on the confirmation screen.
  Future<BookingModel> getBookingById(String id);

  /// Used by the "My Trips" tab to list everything the signed-in
  /// traveler has booked, most recent first.
  Future<List<BookingModel>> fetchUserBookings();
}

class MockBookingRepository implements BookingRepository {
  final Map<String, BookingModel> _bookings = {};

  @override
  Future<BookingModel> submitBooking(BookingModel booking) async {
    await Future.delayed(const Duration(milliseconds: 1400));

    if (booking.travelers <= 0) {
      throw BookingException('Please add at least one traveler.');
    }

    final confirmed = booking.copyWith(status: BookingStatus.confirmed);
    _bookings[confirmed.id] = confirmed;
    return confirmed;
  }

  @override
  Future<BookingModel> getBookingById(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final booking = _bookings[id];
    if (booking == null) {
      throw BookingException('Booking not found.');
    }
    return booking;
  }

  @override
  Future<List<BookingModel>> fetchUserBookings() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final list = _bookings.values.toList();
    list.sort((a, b) => b.departureDate.compareTo(a.departureDate));
    return list;
  }
}
