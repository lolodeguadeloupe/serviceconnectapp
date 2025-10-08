import 'package:flutter/foundation.dart';
import '../models/models.dart';

class BookingProvider with ChangeNotifier {
  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BookingModel> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<BookingModel> get clientBookings => _bookings;
  List<BookingModel> get providerBookings => _bookings;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> loadBookings(String userId, {bool isProvider = false}) async {
    try {
      setLoading(true);
      setError(null);
      
      // TODO: Load bookings from Firestore
      // Filter by clientId or providerId based on user type
      
      // Simulation pour test
      await Future.delayed(const Duration(seconds: 1));
      
      _bookings = [
        BookingModel(
          id: '1',
          serviceId: '1',
          clientId: 'client1',
          providerId: 'provider1',
          requestedDate: DateTime.now().add(const Duration(days: 1)),
          requestedTime: '14:00',
          status: BookingStatus.pending,
          totalPrice: 100.0,
          address: '123 Rue de la Paix, Paris',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          paymentStatus: PaymentStatus.pending,
        ),
      ];
      
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> createBooking({
    required String serviceId,
    required String clientId,
    required String providerId,
    required DateTime requestedDate,
    String? requestedTime,
    required double totalPrice,
    String? notes,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    try {
      setLoading(true);
      setError(null);
      
      final booking = BookingModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        serviceId: serviceId,
        clientId: clientId,
        providerId: providerId,
        requestedDate: requestedDate,
        requestedTime: requestedTime,
        totalPrice: totalPrice,
        notes: notes,
        address: address,
        latitude: latitude,
        longitude: longitude,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      // TODO: Save booking to Firestore
      
      _bookings.add(booking);
      notifyListeners();
      
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) async {
    try {
      setLoading(true);
      
      // TODO: Update booking status in Firestore
      
      int index = _bookings.indexWhere((booking) => booking.id == bookingId);
      if (index != -1) {
        _bookings[index] = _bookings[index].copyWith(status: status);
        notifyListeners();
      }
      
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> cancelBooking(String bookingId, String reason) async {
    try {
      setLoading(true);
      
      // TODO: Update booking in Firestore
      
      int index = _bookings.indexWhere((booking) => booking.id == bookingId);
      if (index != -1) {
        _bookings[index] = _bookings[index].copyWith(
          status: BookingStatus.cancelled,
          cancelReason: reason,
        );
        notifyListeners();
      }
      
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  Future<void> updatePaymentStatus(String bookingId, PaymentStatus paymentStatus) async {
    try {
      setLoading(true);
      
      // TODO: Update payment status in Firestore
      
      int index = _bookings.indexWhere((booking) => booking.id == bookingId);
      if (index != -1) {
        _bookings[index] = _bookings[index].copyWith(paymentStatus: paymentStatus);
        notifyListeners();
      }
      
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }

  BookingModel? getBookingById(String id) {
    try {
      return _bookings.firstWhere((booking) => booking.id == id);
    } catch (e) {
      return null;
    }
  }

  List<BookingModel> getBookingsByStatus(BookingStatus status) {
    return _bookings.where((booking) => booking.status == status).toList();
  }
}