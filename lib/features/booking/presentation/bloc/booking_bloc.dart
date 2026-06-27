import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';
import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc({required BookingRepository bookingRepository})
      : _bookingRepository = bookingRepository,
        super(const BookingInitial()) {
    on<BookingFormSubmitted>(_onFormSubmitted);
    on<BookingReset>((event, emit) => emit(const BookingInitial()));
  }

  final BookingRepository _bookingRepository;

  Future<void> _onFormSubmitted(
    BookingFormSubmitted event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingSubmitting());
    try {
      final nights = event.destination.durationNights ?? 5;
      final double totalPrice =
    (event.destination.pricePerPerson * event.travelers).toDouble();

      final booking = BookingModel(
        id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
        destinationId: event.destination.id,
        destinationTitle: event.destination.title,
        destinationLocation: event.destination.location,
        destinationImageUrl: event.destination.imageUrl,
        fullName: event.fullName,
        email: event.email,
        phoneNumber: event.phoneNumber,
        departureDate: event.departureDate,
        travelers: event.travelers,
        totalPrice: totalPrice,
      );

      final confirmed = await _bookingRepository.submitBooking(booking);
      emit(BookingConfirmed(confirmed));
      // nights kept for parity with detail screen's "4D / 5N" style label
      // if you extend BookingModel to store trip length later.
      assert(nights >= 0);
    } on BookingException catch (e) {
      emit(BookingFailure(e.message));
    } catch (_) {
      emit(const BookingFailure('Could not send your booking request. Please try again.'));
    }
  }
}
