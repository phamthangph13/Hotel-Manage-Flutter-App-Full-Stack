import 'guest.dart';
import 'room.dart';

class Booking {
  final String id;
  final String guestId;
  final Guest? guest;
  final String roomId;
  final Room? room;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int numberOfGuests;
  final double totalAmount;
  final double paidAmount;
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final String? specialRequests;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<BookingServiceModel> services;

  Booking({
    required this.id,
    required this.guestId,
    this.guest,
    required this.roomId,
    this.room,
    required this.checkInDate,
    required this.checkOutDate,
    required this.numberOfGuests,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    required this.paymentStatus,
    this.specialRequests,
    required this.createdAt,
    required this.updatedAt,
    this.services = const [],
  });

  int get numberOfNights {
    return checkOutDate.difference(checkInDate).inDays;
  }

  double get remainingAmount {
    return totalAmount - paidAmount;
  }

  bool get isFullyPaid {
    return paidAmount >= totalAmount;
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    print('DEBUG: Parsing booking JSON: ${json.keys}');
    
    // Handle the case where guestId and roomId are objects (populated data)
    String guestIdStr = '';
    Guest? guestObj;
    if (json['guestId'] is Map<String, dynamic>) {
      print('DEBUG: guestId is object: ${json['guestId']}');
      try {
        guestObj = Guest.fromJson(json['guestId']);
        guestIdStr = guestObj.id;
        print('DEBUG: Parsed guest successfully: ${guestObj.fullName}');
      } catch (e) {
        print('DEBUG: Error parsing guest: $e');
        guestIdStr = json['guestId']['id'] ?? '';
      }
    } else {
      guestIdStr = json['guestId'] ?? '';
      guestObj = json['guest'] != null ? Guest.fromJson(json['guest']) : null;
    }

    String roomIdStr = '';
    Room? roomObj;
    if (json['roomId'] is Map<String, dynamic>) {
      print('DEBUG: roomId is object: ${json['roomId']}');
      try {
        roomObj = Room.fromJson(json['roomId']);
        roomIdStr = roomObj.id;
        print('DEBUG: Parsed room successfully: ${roomObj.roomNumber}');
      } catch (e) {
        print('DEBUG: Error parsing room: $e');
        roomIdStr = json['roomId']['id'] ?? '';
      }
    } else {
      roomIdStr = json['roomId'] ?? '';
      roomObj = json['room'] != null ? Room.fromJson(json['room']) : null;
    }

    return Booking(
      id: json['id'] ?? '',
      guestId: guestIdStr,
      guest: guestObj,
      roomId: roomIdStr,
      room: roomObj,
      checkInDate: DateTime.parse(json['checkInDate']),
      checkOutDate: DateTime.parse(json['checkOutDate']),
      numberOfGuests: json['numberOfGuests'] ?? 1,
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
      status: BookingStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
      specialRequests: json['specialRequests'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      services: (json['services'] as List<dynamic>? ?? [])
          .map((service) => BookingServiceModel.fromJson(service))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'guestId': guestId,
      'guest': guest?.toJson(),
      'roomId': roomId,
      'room': room?.toJson(),
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
      'numberOfGuests': numberOfGuests,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'status': status.toString().split('.').last,
      'paymentStatus': paymentStatus.toString().split('.').last,
      'specialRequests': specialRequests,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'services': services.map((service) => service.toJson()).toList(),
    };
  }

  Booking copyWith({
    String? id,
    String? guestId,
    Guest? guest,
    String? roomId,
    Room? room,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    int? numberOfGuests,
    double? totalAmount,
    double? paidAmount,
    BookingStatus? status,
    PaymentStatus? paymentStatus,
    String? specialRequests,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<BookingServiceModel>? services,
  }) {
    return Booking(
      id: id ?? this.id,
      guestId: guestId ?? this.guestId,
      guest: guest ?? this.guest,
      roomId: roomId ?? this.roomId,
      room: room ?? this.room,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      numberOfGuests: numberOfGuests ?? this.numberOfGuests,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      specialRequests: specialRequests ?? this.specialRequests,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      services: services ?? this.services,
    );
  }
}

class BookingServiceModel {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final DateTime addedAt;

  BookingServiceModel({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.addedAt,
  });

  double get totalPrice => price * quantity;

  factory BookingServiceModel.fromJson(Map<String, dynamic> json) {
    return BookingServiceModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
      addedAt: DateTime.parse(json['addedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'addedAt': addedAt.toIso8601String(),
    };
  }
}

enum BookingStatus {
  pending,
  confirmed,
  checkedIn,
  checkedOut,
  cancelled,
  noShow,
}

enum PaymentStatus {
  pending,
  partial,
  paid,
  refunded,
}

extension BookingStatusExtension on BookingStatus {
  String get displayName {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.checkedIn:
        return 'Checked In';
      case BookingStatus.checkedOut:
        return 'Checked Out';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.noShow:
        return 'No Show';
    }
  }
}

extension PaymentStatusExtension on PaymentStatus {
  String get displayName {
    switch (this) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.partial:
        return 'Partial';
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }
}