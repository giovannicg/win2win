import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String userId;
  final String storeId;
  final String stockId;
  final String bagId;
  final double amount;
  final String status; // pending, reserved, paid, picked_up, cancelled, expired
  final String pickupCode;
  final String pickupWindow;
  final String? paymentId;
  final String? paymentMethod;
  final DateTime createdAt;
  final DateTime? reservedAt;
  final DateTime? paidAt;
  final DateTime? pickedUpAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;

  OrderModel({
    required this.id,
    required this.userId,
    required this.storeId,
    required this.stockId,
    required this.bagId,
    required this.amount,
    required this.status,
    required this.pickupCode,
    required this.pickupWindow,
    this.paymentId,
    this.paymentMethod,
    required this.createdAt,
    this.reservedAt,
    this.paidAt,
    this.pickedUpAt,
    this.cancelledAt,
    this.cancellationReason,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      storeId: data['storeId'] ?? '',
      stockId: data['stockId'] ?? '',
      bagId: data['bagId'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      pickupCode: data['pickupCode'] ?? '',
      pickupWindow: data['pickupWindow'] ?? '18:00-20:00',
      paymentId: data['paymentId'],
      paymentMethod: data['paymentMethod'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      reservedAt: data['reservedAt'] != null
          ? (data['reservedAt'] as Timestamp).toDate()
          : null,
      paidAt: data['paidAt'] != null
          ? (data['paidAt'] as Timestamp).toDate()
          : null,
      pickedUpAt: data['pickedUpAt'] != null
          ? (data['pickedUpAt'] as Timestamp).toDate()
          : null,
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      cancellationReason: data['cancellationReason'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'storeId': storeId,
      'stockId': stockId,
      'bagId': bagId,
      'amount': amount,
      'status': status,
      'pickupCode': pickupCode,
      'pickupWindow': pickupWindow,
      'paymentId': paymentId,
      'paymentMethod': paymentMethod,
      'createdAt': Timestamp.fromDate(createdAt),
      'reservedAt': reservedAt != null ? Timestamp.fromDate(reservedAt!) : null,
      'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
      'pickedUpAt': pickedUpAt != null ? Timestamp.fromDate(pickedUpAt!) : null,
      'cancelledAt':
          cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'cancellationReason': cancellationReason,
    };
  }

  OrderModel copyWith({
    String? status,
    String? paymentId,
    String? paymentMethod,
    DateTime? reservedAt,
    DateTime? paidAt,
    DateTime? pickedUpAt,
    DateTime? cancelledAt,
    String? cancellationReason,
  }) {
    return OrderModel(
      id: id,
      userId: userId,
      storeId: storeId,
      stockId: stockId,
      bagId: bagId,
      amount: amount,
      status: status ?? this.status,
      pickupCode: pickupCode,
      pickupWindow: pickupWindow,
      paymentId: paymentId ?? this.paymentId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt,
      reservedAt: reservedAt ?? this.reservedAt,
      paidAt: paidAt ?? this.paidAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
    );
  }

  bool get isPending => status == 'pending';
  bool get isReserved => status == 'reserved';
  bool get isPaid => status == 'paid';
  bool get isPickedUp => status == 'picked_up';
  bool get isCancelled => status == 'cancelled';
  bool get isExpired => status == 'expired';
  bool get isActive => isPaid || isReserved;
}

