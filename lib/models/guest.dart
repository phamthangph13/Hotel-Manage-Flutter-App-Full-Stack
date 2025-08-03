class Guest {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? address;
  final String? nationality;
  final String? idNumber;
  final DateTime? dateOfBirth;
  final GuestType type;
  final DateTime createdAt;
  final DateTime updatedAt;

  Guest({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.address,
    this.nationality,
    this.idNumber,
    this.dateOfBirth,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'],
      nationality: json['nationality'],
      idNumber: json['idNumber'],
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      type: GuestType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => GuestType.individual,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'address': address,
      'nationality': nationality,
      'idNumber': idNumber,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'type': type.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Guest copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? address,
    String? nationality,
    String? idNumber,
    DateTime? dateOfBirth,
    GuestType? type,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Guest(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      nationality: nationality ?? this.nationality,
      idNumber: idNumber ?? this.idNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum GuestType {
  individual,
  business,
  group,
}

extension GuestTypeExtension on GuestType {
  String get displayName {
    switch (this) {
      case GuestType.individual:
        return 'Cá nhân';
      case GuestType.business:
        return 'Doanh nghiệp';
      case GuestType.group:
        return 'Nhóm';
    }
  }
}