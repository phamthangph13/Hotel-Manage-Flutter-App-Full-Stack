import '../models/booking.dart';
import 'api_service.dart';

class BookingService {
  // Get all bookings with pagination
  static Future<Map<String, dynamic>> getAllBookings({
    int page = 1,
    int limit = 10,
    String? status,
    String? guestId,
    String? roomId,
    String? sortBy,
    String? sortOrder,
  }) async {
    String endpoint = '/bookings?page=$page&limit=$limit';
    
    if (status != null && status.isNotEmpty) {
      endpoint += '&status=$status';
    }
    if (guestId != null && guestId.isNotEmpty) {
      endpoint += '&guestId=$guestId';
    }
    if (roomId != null && roomId.isNotEmpty) {
      endpoint += '&roomId=$roomId';
    }
    if (sortBy != null && sortBy.isNotEmpty) {
      endpoint += '&sortBy=$sortBy';
    }
    if (sortOrder != null && sortOrder.isNotEmpty) {
      endpoint += '&sortOrder=$sortOrder';
    }

    final response = await ApiService.get(endpoint);
    return response;
  }

  // Get booking by ID
  static Future<Booking> getBookingById(String id) async {
    final response = await ApiService.get('/bookings/$id');
    return Booking.fromJson(response['data']);
  }

  // Create new booking
  static Future<Booking> createBooking(Map<String, dynamic> bookingData) async {
    final response = await ApiService.post('/bookings', bookingData);
    return Booking.fromJson(response['data']);
  }

  // Update booking
  static Future<Booking> updateBooking(String id, Map<String, dynamic> bookingData) async {
    final response = await ApiService.put('/bookings/$id', bookingData);
    return Booking.fromJson(response['data']);
  }

  // Delete booking
  static Future<void> deleteBooking(String id) async {
    await ApiService.delete('/bookings/$id');
  }

  // Cancel booking
  static Future<Booking> cancelBooking(String id, {String? reason}) async {
    final data = reason != null ? {'reason': reason} : <String, dynamic>{};
    final response = await ApiService.put('/bookings/$id/cancel', data);
    return Booking.fromJson(response['data']);
  }

  // Check in guest
  static Future<Booking> checkInGuest(String id) async {
    final response = await ApiService.put('/bookings/$id/checkin', {});
    return Booking.fromJson(response['data']);
  }

  // Check out guest
  static Future<Booking> checkOutGuest(String id) async {
    final response = await ApiService.put('/bookings/$id/checkout', {});
    return Booking.fromJson(response['data']);
  }

  // Get bookings by date range
  static Future<List<Booking>> getBookingsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final endpoint = '/bookings/date-range?startDate=${startDate.toIso8601String()}&endDate=${endDate.toIso8601String()}';
    final response = await ApiService.get(endpoint);
    final List<dynamic> bookingsJson = response['data'];
    return bookingsJson.map((json) => Booking.fromJson(json)).toList();
  }

  // Get today's check-ins
  static Future<List<Booking>> getTodayCheckIns() async {
    final response = await ApiService.get('/bookings/today/checkins');
    final List<dynamic> bookingsJson = response['data'];
    return bookingsJson.map((json) => Booking.fromJson(json)).toList();
  }

  // Get today's check-outs
  static Future<List<Booking>> getTodayCheckOuts() async {
    final response = await ApiService.get('/bookings/today/checkouts');
    final List<dynamic> bookingsJson = response['data'];
    return bookingsJson.map((json) => Booking.fromJson(json)).toList();
  }

  // Check room availability
  static Future<bool> checkRoomAvailability(
    String roomId,
    DateTime checkIn,
    DateTime checkOut,
  ) async {
    final endpoint = '/bookings/availability?roomId=$roomId&checkIn=${checkIn.toIso8601String()}&checkOut=${checkOut.toIso8601String()}';
    final response = await ApiService.get(endpoint);
    return response['available'] ?? false;
  }

  // Add payment to booking
  static Future<Booking> addPayment(
    String id,
    Map<String, dynamic> paymentData,
  ) async {
    final response = await ApiService.post('/bookings/$id/payments', paymentData);
    return Booking.fromJson(response['data']);
  }

  // Add service to booking
  static Future<Booking> addService(
    String id,
    Map<String, dynamic> serviceData,
  ) async {
    final response = await ApiService.post('/bookings/$id/services', serviceData);
    return Booking.fromJson(response['data']);
  }

  // Get booking statistics
  static Future<Map<String, dynamic>> getBookingStatistics() async {
    final response = await ApiService.get('/bookings/stats');
    return response['data'];
  }

  // Convert Booking object to JSON for API calls
  static Map<String, dynamic> bookingToJson(Booking booking) {
    return {
      'guestId': booking.guestId,
      'roomId': booking.roomId,
      'checkInDate': booking.checkInDate.toIso8601String(),
      'checkOutDate': booking.checkOutDate.toIso8601String(),
      'numberOfGuests': booking.numberOfGuests,
      'totalAmount': booking.totalAmount,
      'status': booking.status,
      'specialRequests': booking.specialRequests,
      'paymentStatus': booking.paymentStatus,
    };
  }

  // Calculate booking total
  static double calculateBookingTotal(
    double pricePerNight,
    DateTime checkIn,
    DateTime checkOut,
    {double taxRate = 0.1, double serviceCharge = 0.05}
  ) {
    final nights = checkOut.difference(checkIn).inDays;
    final subtotal = pricePerNight * nights;
    final tax = subtotal * taxRate;
    final service = subtotal * serviceCharge;
    return subtotal + tax + service;
  }
}