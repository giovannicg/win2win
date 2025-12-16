import 'package:cloud_firestore/cloud_firestore.dart';

class MysteryBagModel {
  final String id;
  final String storeId;
  final String name;
  final String description;
  final String category;
  final double originalPrice;
  final double salePrice;
  final String? photoUrl;
  final bool active;
  final DateTime createdAt;
  final DateTime? updatedAt;

  MysteryBagModel({
    required this.id,
    required this.storeId,
    required this.name,
    required this.description,
    required this.category,
    required this.originalPrice,
    required this.salePrice,
    this.photoUrl,
    this.active = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory MysteryBagModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MysteryBagModel(
      id: doc.id,
      storeId: data['storeId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      originalPrice: (data['originalPrice'] ?? 0).toDouble(),
      salePrice: (data['salePrice'] ?? 0).toDouble(),
      photoUrl: data['photoUrl'],
      active: data['active'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'storeId': storeId,
      'name': name,
      'description': description,
      'category': category,
      'originalPrice': originalPrice,
      'salePrice': salePrice,
      'photoUrl': photoUrl,
      'active': active,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  MysteryBagModel copyWith({
    String? name,
    String? description,
    String? category,
    double? originalPrice,
    double? salePrice,
    String? photoUrl,
    bool? active,
    DateTime? updatedAt,
  }) {
    return MysteryBagModel(
      id: id,
      storeId: storeId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      originalPrice: originalPrice ?? this.originalPrice,
      salePrice: salePrice ?? this.salePrice,
      photoUrl: photoUrl ?? this.photoUrl,
      active: active ?? this.active,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  double get discountPercentage {
    if (originalPrice == 0) return 0;
    return ((originalPrice - salePrice) / originalPrice * 100);
  }

  double get savings => originalPrice - salePrice;
}

