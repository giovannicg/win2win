import 'package:cloud_firestore/cloud_firestore.dart';

class StoreModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String address;
  final GeoPoint location;
  final String geohash;
  final List<String> photos;
  final String phone;
  final String? email;
  final String category;
  final Map<String, String> schedule; // {'monday': '09:00-18:00', ...}
  final String pickupWindow; // '18:00-20:00'
  final bool active;
  final bool verified;
  final DateTime createdAt;
  final DateTime? updatedAt;

  StoreModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.address,
    required this.location,
    required this.geohash,
    required this.photos,
    required this.phone,
    this.email,
    required this.category,
    required this.schedule,
    required this.pickupWindow,
    this.active = true,
    this.verified = false,
    required this.createdAt,
    this.updatedAt,
  });

  factory StoreModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StoreModel(
      id: doc.id,
      ownerId: data['ownerId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      address: data['address'] ?? '',
      location: data['location'] as GeoPoint,
      geohash: data['geohash'] ?? '',
      photos: List<String>.from(data['photos'] ?? []),
      phone: data['phone'] ?? '',
      email: data['email'],
      category: data['category'] ?? '',
      schedule: Map<String, String>.from(data['schedule'] ?? {}),
      pickupWindow: data['pickupWindow'] ?? '18:00-20:00',
      active: data['active'] ?? true,
      verified: data['verified'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'address': address,
      'location': location,
      'geohash': geohash,
      'photos': photos,
      'phone': phone,
      'email': email,
      'category': category,
      'schedule': schedule,
      'pickupWindow': pickupWindow,
      'active': active,
      'verified': verified,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  StoreModel copyWith({
    String? name,
    String? description,
    String? address,
    GeoPoint? location,
    String? geohash,
    List<String>? photos,
    String? phone,
    String? email,
    String? category,
    Map<String, String>? schedule,
    String? pickupWindow,
    bool? active,
    bool? verified,
    DateTime? updatedAt,
  }) {
    return StoreModel(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      location: location ?? this.location,
      geohash: geohash ?? this.geohash,
      photos: photos ?? this.photos,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      category: category ?? this.category,
      schedule: schedule ?? this.schedule,
      pickupWindow: pickupWindow ?? this.pickupWindow,
      active: active ?? this.active,
      verified: verified ?? this.verified,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  double get latitude => location.latitude;
  double get longitude => location.longitude;
}

