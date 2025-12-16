import 'package:cloud_firestore/cloud_firestore.dart';

class DailyStockModel {
  final String id;
  final String bagId;
  final String storeId;
  final DateTime date;
  final int totalQuantity;
  final int availableQuantity;
  final String pickupWindow;
  final bool active;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DailyStockModel({
    required this.id,
    required this.bagId,
    required this.storeId,
    required this.date,
    required this.totalQuantity,
    required this.availableQuantity,
    required this.pickupWindow,
    this.active = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory DailyStockModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DailyStockModel(
      id: doc.id,
      bagId: data['bagId'] ?? '',
      storeId: data['storeId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      totalQuantity: data['totalQuantity'] ?? 0,
      availableQuantity: data['availableQuantity'] ?? 0,
      pickupWindow: data['pickupWindow'] ?? '18:00-20:00',
      active: data['active'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bagId': bagId,
      'storeId': storeId,
      'date': Timestamp.fromDate(date),
      'totalQuantity': totalQuantity,
      'availableQuantity': availableQuantity,
      'pickupWindow': pickupWindow,
      'active': active,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  DailyStockModel copyWith({
    int? totalQuantity,
    int? availableQuantity,
    String? pickupWindow,
    bool? active,
    DateTime? updatedAt,
  }) {
    return DailyStockModel(
      id: id,
      bagId: bagId,
      storeId: storeId,
      date: date,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      pickupWindow: pickupWindow ?? this.pickupWindow,
      active: active ?? this.active,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  bool get isAvailable => active && availableQuantity > 0;
  bool get isSoldOut => availableQuantity == 0;
  int get soldQuantity => totalQuantity - availableQuantity;
  double get soldPercentage {
    if (totalQuantity == 0) return 0;
    return (soldQuantity / totalQuantity * 100);
  }
}

