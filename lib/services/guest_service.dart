import '../models/guest.dart';
import 'api_service.dart';

class GuestService {
  // Get all guests with pagination
  static Future<Map<String, dynamic>> getAllGuests({
    int page = 1,
    int limit = 10,
    String? search,
    String? type,
    String? sortBy,
    String? sortOrder,
  }) async {
    String endpoint = '/guests?page=$page&limit=$limit';
    
    if (search != null && search.isNotEmpty) {
      endpoint += '&search=$search';
    }
    if (type != null && type.isNotEmpty) {
      endpoint += '&type=$type';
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

  // Get guest by ID
  static Future<Guest> getGuestById(String id) async {
    final response = await ApiService.get('/guests/$id');
    return Guest.fromJson(response['data']);
  }

  // Create new guest
  static Future<Guest> createGuest(Map<String, dynamic> guestData) async {
    final response = await ApiService.post('/guests', guestData);
    return Guest.fromJson(response['data']);
  }

  // Update guest
  static Future<Guest> updateGuest(String id, Map<String, dynamic> guestData) async {
    final response = await ApiService.put('/guests/$id', guestData);
    return Guest.fromJson(response['data']);
  }

  // Delete guest (soft delete)
  static Future<void> deleteGuest(String id) async {
    await ApiService.delete('/guests/$id');
  }

  // Search guests
  static Future<List<Guest>> searchGuests(String query) async {
    final response = await ApiService.get('/guests/search?q=$query');
    final List<dynamic> guestsJson = response['data'];
    return guestsJson.map((json) => Guest.fromJson(json)).toList();
  }

  // Get guests by type
  static Future<List<Guest>> getGuestsByType(String type) async {
    final response = await ApiService.get('/guests/type/$type');
    final List<dynamic> guestsJson = response['data'];
    return guestsJson.map((json) => Guest.fromJson(json)).toList();
  }

  // Check if email exists
  static Future<bool> checkEmailExists(String email) async {
    try {
      final response = await ApiService.get('/guests/check-email?email=$email');
      return response['exists'] ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get guest statistics
  static Future<Map<String, dynamic>> getGuestStatistics() async {
    final response = await ApiService.get('/guests/stats');
    return response['data'];
  }

  // Convert Guest object to JSON for API calls
  static Map<String, dynamic> guestToJson(Guest guest) {
    return {
      'firstName': guest.firstName,
      'lastName': guest.lastName,
      'email': guest.email,
      'phone': guest.phone,
      'address': guest.address,
      'nationality': guest.nationality,
      'idNumber': guest.idNumber,
      'dateOfBirth': guest.dateOfBirth?.toIso8601String(),
      'type': guest.type,
    };
  }
}