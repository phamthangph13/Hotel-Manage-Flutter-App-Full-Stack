import '../models/room.dart';
import 'api_service.dart';

class RoomService {
  // Get all rooms with pagination
  static Future<Map<String, dynamic>> getAllRooms({
    int page = 1,
    int limit = 10,
    String? type,
    String? status,
    int? floor,
    String? sortBy,
    String? sortOrder,
  }) async {
    String endpoint = '/rooms?page=$page&limit=$limit';
    
    if (type != null && type.isNotEmpty) {
      endpoint += '&type=$type';
    }
    if (status != null && status.isNotEmpty) {
      endpoint += '&status=$status';
    }
    if (floor != null) {
      endpoint += '&floor=$floor';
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

  // Get room by ID
  static Future<Room> getRoomById(String id) async {
    final response = await ApiService.get('/rooms/$id');
    return Room.fromJson(response['data']);
  }

  // Create new room
  static Future<Room> createRoom(Map<String, dynamic> roomData) async {
    final response = await ApiService.post('/rooms', roomData);
    return Room.fromJson(response['data']);
  }

  // Update room
  static Future<Room> updateRoom(String id, Map<String, dynamic> roomData) async {
    final response = await ApiService.put('/rooms/$id', roomData);
    return Room.fromJson(response['data']);
  }

  // Delete room (soft delete)
  static Future<void> deleteRoom(String id) async {
    await ApiService.delete('/rooms/$id');
  }

  // Get available rooms
  static Future<List<Room>> getAvailableRooms({
    DateTime? checkIn,
    DateTime? checkOut,
    int? capacity,
  }) async {
    String endpoint = '/rooms/available';
    List<String> params = [];
    
    if (checkIn != null) {
      params.add('checkIn=${checkIn.toIso8601String()}');
    }
    if (checkOut != null) {
      params.add('checkOut=${checkOut.toIso8601String()}');
    }
    if (capacity != null) {
      params.add('capacity=$capacity');
    }
    
    if (params.isNotEmpty) {
      endpoint += '?${params.join('&')}';
    }

    final response = await ApiService.get(endpoint);
    final List<dynamic> roomsJson = response['data'];
    return roomsJson.map((json) => Room.fromJson(json)).toList();
  }

  // Get rooms by type
  static Future<List<Room>> getRoomsByType(String type) async {
    final response = await ApiService.get('/rooms/type/$type');
    final List<dynamic> roomsJson = response['data'];
    return roomsJson.map((json) => Room.fromJson(json)).toList();
  }

  // Get rooms by floor
  static Future<List<Room>> getRoomsByFloor(int floor) async {
    final response = await ApiService.get('/rooms/floor/$floor');
    final List<dynamic> roomsJson = response['data'];
    return roomsJson.map((json) => Room.fromJson(json)).toList();
  }

  // Update room status
  static Future<Room> updateRoomStatus(String id, String status) async {
    final response = await ApiService.put('/rooms/$id/status', {'status': status});
    return Room.fromJson(response['data']);
  }

  // Mark room as cleaned
  static Future<Room> markRoomCleaned(String id) async {
    final response = await ApiService.put('/rooms/$id/cleaned', {});
    return Room.fromJson(response['data']);
  }

  // Mark room for maintenance
  static Future<Room> markRoomMaintenance(String id) async {
    final response = await ApiService.put('/rooms/$id/maintenance', {});
    return Room.fromJson(response['data']);
  }

  // Check if room number exists
  static Future<bool> checkRoomNumberExists(String roomNumber) async {
    try {
      final response = await ApiService.get('/rooms/check-number?roomNumber=$roomNumber');
      return response['exists'] ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get room statistics
  static Future<Map<String, dynamic>> getRoomStatistics() async {
    final response = await ApiService.get('/rooms/stats');
    return response['data'];
  }

  // Convert Room object to JSON for API calls
  static Map<String, dynamic> roomToJson(Room room) {
    return {
      'roomNumber': room.roomNumber,
      'type': room.type,
      'status': room.status,
      'pricePerNight': room.pricePerNight,
      'capacity': room.capacity,
      'amenities': room.amenities,
      'description': room.description,
      'images': room.images,
      'floor': room.floor,
    };
  }
}