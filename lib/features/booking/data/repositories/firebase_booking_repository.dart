import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/booking_model.dart';
import 'booking_repository.dart';

/// Real Firestore-backed [BookingRepository]. Bookings are written to a
/// top-level `bookings` collection with a `userId` field so each
/// traveler's history can be queried (`MyTripsScreen` uses
/// [fetchBookingsForCurrentUser]).
///
/// Swap this in for [MockBookingRepository] in `app.dart` once Firebase
/// is configured.
class FirebaseBookingRepository implements BookingRepository {
  FirebaseBookingRepository({FirebaseFirestore? firestore, fb.FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? fb.FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final fb.FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _bookings => _firestore.collection('bookings');

  @override
  Future<BookingModel> submitBooking(BookingModel booking) async {
    if (booking.travelers <= 0) {
      throw BookingException('Please add at least one traveler.');
    }

    final uid = _auth.currentUser?.uid;
    final confirmed = booking.copyWith(status: BookingStatus.confirmed);

    try {
      await _bookings.doc(confirmed.id).set({
        'userId': uid,
        'destinationId': confirmed.destinationId,
        'destinationTitle': confirmed.destinationTitle,
        'destinationLocation': confirmed.destinationLocation,
        'destinationImageUrl': confirmed.destinationImageUrl,
        'fullName': confirmed.fullName,
        'email': confirmed.email,
        'phoneNumber': confirmed.phoneNumber,
        'departureDate': Timestamp.fromDate(confirmed.departureDate),
        'travelers': confirmed.travelers,
        'totalPrice': confirmed.totalPrice,
        'status': confirmed.status.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return confirmed;
    } catch (_) {
      throw BookingException('Could not save your booking. Please try again.');
    }
  }

  @override
  Future<BookingModel> getBookingById(String id) async {
    final doc = await _bookings.doc(id).get();
    if (!doc.exists) {
      throw BookingException('Booking not found.');
    }
    return _fromDoc(doc);
  }

  /// Used by `MyTripsScreen` to list everything the signed-in traveler has
  /// booked, most recent first.
  @override
  Future<List<BookingModel>> fetchUserBookings() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];

    final snapshot = await _bookings
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map(_fromDoc).toList();
  }

  BookingModel _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return BookingModel(
      id: doc.id,
      destinationId: data['destinationId'] as String,
      destinationTitle: data['destinationTitle'] as String,
      destinationLocation: data['destinationLocation'] as String,
      destinationImageUrl: data['destinationImageUrl'] as String,
      fullName: data['fullName'] as String,
      email: data['email'] as String,
      phoneNumber: data['phoneNumber'] as String,
      departureDate: (data['departureDate'] as Timestamp).toDate(),
      travelers: data['travelers'] as int,
      totalPrice: (data['totalPrice'] as num).toDouble(),
      status: BookingStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => BookingStatus.confirmed,
      ),
    );
  }
}
