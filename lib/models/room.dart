class Room {
  final String id;
  final String roomNumber;
  final RoomType type;
  final RoomStatus status;
  final double pricePerNight;
  final int capacity;
  final List<String> amenities;
  final String description;
  final List<String> images;
  final int floor;

  Room({
    required this.id,
    required this.roomNumber,
    required this.type,
    required this.status,
    required this.pricePerNight,
    required this.capacity,
    required this.amenities,
    required this.description,
    required this.images,
    required this.floor,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] ?? '',
      roomNumber: json['roomNumber'] ?? '',
      type: RoomType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => RoomType.standard,
      ),
      status: RoomStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => RoomStatus.available,
      ),
      pricePerNight: (json['pricePerNight'] ?? 0).toDouble(),
      capacity: json['capacity'] ?? 1,
      amenities: List<String>.from(json['amenities'] ?? []),
      description: json['description'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      floor: json['floor'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomNumber': roomNumber,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'pricePerNight': pricePerNight,
      'capacity': capacity,
      'amenities': amenities,
      'description': description,
      'images': images,
      'floor': floor,
    };
  }

  Room copyWith({
    String? id,
    String? roomNumber,
    RoomType? type,
    RoomStatus? status,
    double? pricePerNight,
    int? capacity,
    List<String>? amenities,
    String? description,
    List<String>? images,
    int? floor,
  }) {
    return Room(
      id: id ?? this.id,
      roomNumber: roomNumber ?? this.roomNumber,
      type: type ?? this.type,
      status: status ?? this.status,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      capacity: capacity ?? this.capacity,
      amenities: amenities ?? this.amenities,
      description: description ?? this.description,
      images: images ?? this.images,
      floor: floor ?? this.floor,
    );
  }
}

enum RoomType {
  standard,
  deluxe,
  suite,
  presidential,
}

enum RoomStatus {
  available,
  occupied,
  maintenance,
  cleaning,
  reserved,
}

extension RoomTypeExtension on RoomType {
  String get displayName {
    switch (this) {
      case RoomType.standard:
        return 'Standard';
      case RoomType.deluxe:
        return 'Deluxe';
      case RoomType.suite:
        return 'Suite';
      case RoomType.presidential:
        return 'Presidential';
    }
  }
}

extension RoomStatusExtension on RoomStatus {
  String get displayName {
    switch (this) {
      case RoomStatus.available:
        return 'Available';
      case RoomStatus.occupied:
        return 'Occupied';
      case RoomStatus.maintenance:
        return 'Maintenance';
      case RoomStatus.cleaning:
        return 'Cleaning';
      case RoomStatus.reserved:
        return 'Reserved';
    }
  }
}