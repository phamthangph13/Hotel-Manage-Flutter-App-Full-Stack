import 'package:flutter/foundation.dart';
import '../models/guest.dart';
import '../models/room.dart';
import '../models/booking.dart';
import '../services/guest_service.dart';
import '../services/room_service.dart';
import '../services/booking_service.dart';
import '../services/api_service.dart';

class HotelProvider with ChangeNotifier {
  // Loading states
  bool _isLoading = false;
  bool _isGuestsLoading = false;
  bool _isRoomsLoading = false;
  bool _isBookingsLoading = false;

  // Data
  List<Guest> _guests = [];
  List<Room> _rooms = [];
  List<Booking> _bookings = [];
  Map<String, dynamic> _statistics = {};

  // Pagination
  int _currentGuestPage = 1;
  int _currentRoomPage = 1;
  int _currentBookingPage = 1;
  int _totalGuestPages = 1;
  int _totalRoomPages = 1;
  int _totalBookingPages = 1;

  // Error handling
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isGuestsLoading => _isGuestsLoading;
  bool get isRoomsLoading => _isRoomsLoading;
  bool get isBookingsLoading => _isBookingsLoading;
  
  List<Guest> get guests => _guests;
  List<Room> get rooms => _rooms;
  List<Booking> get bookings => _bookings;
  Map<String, dynamic> get statistics => _statistics;
  
  int get currentGuestPage => _currentGuestPage;
  int get currentRoomPage => _currentRoomPage;
  int get currentBookingPage => _currentBookingPage;
  int get totalGuestPages => _totalGuestPages;
  int get totalRoomPages => _totalRoomPages;
  int get totalBookingPages => _totalBookingPages;
  
  String? get error => _errorMessage;
  
  String? get errorMessage => _errorMessage;

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Set error
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Check API health
  Future<bool> checkApiHealth() async {
    try {
      return await ApiService.checkHealth();
    } catch (e) {
      _setError('Failed to connect to server: ${e.toString()}');
      return false;
    }
  }

  // Guest operations
  Future<void> loadGuests({
    int page = 1,
    int limit = 10,
    String? search,
    String? type,
    String? sortBy,
    String? sortOrder,
  }) async {
    _isGuestsLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await GuestService.getAllGuests(
        page: page,
        limit: limit,
        search: search,
        type: type,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );

      final List<dynamic> guestsJson = response['data'];
      _guests = guestsJson.map((json) => Guest.fromJson(json)).toList();
      _currentGuestPage = response['pagination']['currentPage'];
      _totalGuestPages = response['pagination']['totalPages'];
    } catch (e) {
      _setError('Failed to load guests: ${e.toString()}');
    } finally {
      _isGuestsLoading = false;
      notifyListeners();
    }
  }

  Future<Guest?> createGuest(Map<String, dynamic> guestData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final guest = await GuestService.createGuest(guestData);
      _guests.insert(0, guest);
      notifyListeners();
      return guest;
    } catch (e) {
      _setError('Failed to create guest: ${e.toString()}');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Guest?> updateGuest(String id, Map<String, dynamic> guestData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedGuest = await GuestService.updateGuest(id, guestData);
      final index = _guests.indexWhere((guest) => guest.id == id);
      if (index != -1) {
        _guests[index] = updatedGuest;
      }
      notifyListeners();
      return updatedGuest;
    } catch (e) {
      _setError('Failed to update guest: ${e.toString()}');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteGuest(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await GuestService.deleteGuest(id);
      _guests.removeWhere((guest) => guest.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete guest: ${e.toString()}');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Room operations
  Future<void> loadRooms({
    int page = 1,
    int limit = 10,
    String? type,
    String? status,
    int? floor,
    String? sortBy,
    String? sortOrder,
  }) async {
    _isRoomsLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await RoomService.getAllRooms(
        page: page,
        limit: limit,
        type: type,
        status: status,
        floor: floor,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );

      final List<dynamic> roomsJson = response['data'];
      _rooms = roomsJson.map((json) => Room.fromJson(json)).toList();
      _currentRoomPage = response['pagination']['currentPage'];
      _totalRoomPages = response['pagination']['totalPages'];
    } catch (e) {
      _setError('Failed to load rooms: ${e.toString()}');
    } finally {
      _isRoomsLoading = false;
      notifyListeners();
    }
  }

  Future<Room?> createRoom(Map<String, dynamic> roomData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final room = await RoomService.createRoom(roomData);
      _rooms.insert(0, room);
      notifyListeners();
      return room;
    } catch (e) {
      _setError('Failed to create room: ${e.toString()}');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateRoom(String id, Map<String, dynamic> roomData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedRoom = await RoomService.updateRoom(id, roomData);
      final index = _rooms.indexWhere((room) => room.id == id);
      if (index != -1) {
        _rooms[index] = updatedRoom;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update room: ${e.toString()}');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteRoom(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await RoomService.deleteRoom(id);
      _rooms.removeWhere((room) => room.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete room: ${e.toString()}');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Room?> updateRoomStatus(String id, String status) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedRoom = await RoomService.updateRoomStatus(id, status);
      final index = _rooms.indexWhere((room) => room.id == id);
      if (index != -1) {
        _rooms[index] = updatedRoom;
      }
      notifyListeners();
      return updatedRoom;
    } catch (e) {
      _setError('Failed to update room status: ${e.toString()}');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Booking operations
  Future<void> loadBookings({
    int page = 1,
    int limit = 10,
    String? status,
    String? guestId,
    String? roomId,
    String? sortBy,
    String? sortOrder,
  }) async {
    _isBookingsLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await BookingService.getAllBookings(
        page: page,
        limit: limit,
        status: status,
        guestId: guestId,
        roomId: roomId,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );

      final List<dynamic> bookingsJson = response['data'];
      print('DEBUG: Loaded ${bookingsJson.length} bookings from API');
      print('DEBUG: First booking data: ${bookingsJson.isNotEmpty ? bookingsJson.first : 'No bookings'}');
      
      try {
        _bookings = bookingsJson.map((json) {
          try {
            return Booking.fromJson(json);
          } catch (e) {
            print('DEBUG: Error parsing booking: $e');
            print('DEBUG: Booking JSON: $json');
            rethrow;
          }
        }).toList();
        print('DEBUG: Parsed ${_bookings.length} bookings successfully');
        if (_bookings.isNotEmpty) {
          print('DEBUG: First booking guest: ${_bookings.first.guest?.fullName}');
          print('DEBUG: First booking room: ${_bookings.first.room?.roomNumber}');
        }
      } catch (e) {
        print('DEBUG: Error parsing all bookings: $e');
        _bookings = [];
      }
      
      _currentBookingPage = response['pagination']['currentPage'];
      _totalBookingPages = response['pagination']['totalPages'];
    } catch (e) {
      _setError('Failed to load bookings: ${e.toString()}');
    } finally {
      _isBookingsLoading = false;
      notifyListeners();
    }
  }

  Future<Booking?> createBooking(Map<String, dynamic> bookingData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final booking = await BookingService.createBooking(bookingData);
      _bookings.insert(0, booking);
      notifyListeners();
      return booking;
    } catch (e) {
      _setError('Failed to create booking: ${e.toString()}');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Booking?> checkInGuest(String bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedBooking = await BookingService.checkInGuest(bookingId);
      final index = _bookings.indexWhere((booking) => booking.id == bookingId);
      if (index != -1) {
        _bookings[index] = updatedBooking;
      }
      notifyListeners();
      return updatedBooking;
    } catch (e) {
      _setError('Failed to check in guest: ${e.toString()}');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Booking?> checkOutGuest(String bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedBooking = await BookingService.checkOutGuest(bookingId);
      final index = _bookings.indexWhere((booking) => booking.id == bookingId);
      if (index != -1) {
        _bookings[index] = updatedBooking;
      }
      notifyListeners();
      return updatedBooking;
    } catch (e) {
      _setError('Failed to check out guest: ${e.toString()}');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateBooking(String id, Map<String, dynamic> bookingData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedBooking = await BookingService.updateBooking(id, bookingData);
      final index = _bookings.indexWhere((booking) => booking.id == id);
      if (index != -1) {
        _bookings[index] = updatedBooking;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update booking: ${e.toString()}');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteBooking(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await BookingService.deleteBooking(id);
      _bookings.removeWhere((booking) => booking.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete booking: ${e.toString()}');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load statistics
  Future<void> loadStatistics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final guestStats = await GuestService.getGuestStatistics();
      final roomStats = await RoomService.getRoomStatistics();
      final bookingStats = await BookingService.getBookingStatistics();

      _statistics = {
        'guests': guestStats,
        'rooms': roomStats,
        'bookings': bookingStats,
      };
    } catch (e) {
      _setError('Failed to load statistics: ${e.toString()}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([
      loadGuests(),
      loadRooms(),
      loadBookings(),
      loadStatistics(),
    ]);
  }
}