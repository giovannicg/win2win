import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/order_model.dart';
import '../utils/constants.dart';
import 'firebase_service.dart';
import 'daily_stock_service.dart';

class OrderService {
  final _dailyStockService = DailyStockService();
  final _uuid = const Uuid();

  // Crear orden y reservar stock
  Future<String?> createOrder({
    required String userId,
    required String storeId,
    required String stockId,
    required String bagId,
    required double amount,
    required String pickupWindow,
  }) async {
    try {
      // Generar código de retiro único
      final pickupCode = _generatePickupCode();

      final order = OrderModel(
        id: '',
        userId: userId,
        storeId: storeId,
        stockId: stockId,
        bagId: bagId,
        amount: amount,
        status: AppConstants.orderStatusReserved,
        pickupCode: pickupCode,
        pickupWindow: pickupWindow,
        createdAt: DateTime.now(),
        reservedAt: DateTime.now(),
      );

      // Decrementar stock
      final stockDecremented =
          await _dailyStockService.decrementStock(stockId, 1);

      if (!stockDecremented) {
        throw Exception('Could not reserve stock');
      }

      // Crear orden
      final docRef = await FirebaseService.ordersCollection.add(order.toMap());

      // Programar expiración de reserva (5 minutos)
      _scheduleReservationExpiration(docRef.id);

      return docRef.id;
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  // Confirmar pago de orden
  Future<bool> confirmPayment({
    required String orderId,
    required String paymentId,
    String? paymentMethod,
  }) async {
    try {
      await FirebaseService.ordersCollection.doc(orderId).update({
        'status': AppConstants.orderStatusPaid,
        'paymentId': paymentId,
        'paymentMethod': paymentMethod ?? 'payphone',
        'paidAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error confirming payment: $e');
      return false;
    }
  }

  // Marcar orden como recogida
  Future<bool> markAsPickedUp(String orderId) async {
    try {
      await FirebaseService.ordersCollection.doc(orderId).update({
        'status': AppConstants.orderStatusPickedUp,
        'pickedUpAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error marking order as picked up: $e');
      return false;
    }
  }

  // Cancelar orden
  Future<bool> cancelOrder({
    required String orderId,
    String? reason,
  }) async {
    try {
      final doc = await FirebaseService.ordersCollection.doc(orderId).get();
      if (!doc.exists) return false;

      final order = OrderModel.fromFirestore(doc);

      // Si está reservada o pagada, devolver el stock
      if (order.isReserved || order.isPaid) {
        await _dailyStockService.incrementStock(order.stockId, 1);
      }

      await FirebaseService.ordersCollection.doc(orderId).update({
        'status': AppConstants.orderStatusCancelled,
        'cancelledAt': Timestamp.now(),
        'cancellationReason': reason ?? 'Cancelled by user',
      });

      return true;
    } catch (e) {
      print('Error cancelling order: $e');
      return false;
    }
  }

  // Obtener orden por ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc = await FirebaseService.ordersCollection.doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting order: $e');
      return null;
    }
  }

  // Stream de pedidos de un usuario
  Stream<List<OrderModel>> streamUserOrders(String userId) {
    return FirebaseService.ordersCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  // Stream de pedidos de una tienda
  Stream<List<OrderModel>> streamStoreOrders(String storeId) {
    return FirebaseService.ordersCollection
        .where('storeId', isEqualTo: storeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  // Stream de pedidos activos de una tienda (pagados pero no recogidos)
  Stream<List<OrderModel>> streamActiveStoreOrders(String storeId) {
    return FirebaseService.ordersCollection
        .where('storeId', isEqualTo: storeId)
        .where('status', isEqualTo: AppConstants.orderStatusPaid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList());
  }

  // Generar código de retiro alfanumérico
  String _generatePickupCode() {
    // Generar código de 6 caracteres
    final uuid = _uuid.v4();
    return uuid.substring(0, 6).toUpperCase();
  }

  // Programar expiración de reserva
  void _scheduleReservationExpiration(String orderId) {
    Future.delayed(
      Duration(minutes: AppConstants.reservationTimeoutMinutes),
      () async {
        try {
          final doc = await FirebaseService.ordersCollection.doc(orderId).get();
          if (!doc.exists) return;

          final order = OrderModel.fromFirestore(doc);

          // Si sigue reservada (no pagada), expirarla
          if (order.isReserved) {
            await cancelOrder(
              orderId: orderId,
              reason: 'Reservation expired',
            );
          }
        } catch (e) {
          print('Error expiring reservation: $e');
        }
      },
    );
  }

  // Validar código de retiro
  Future<OrderModel?> validatePickupCode({
    required String storeId,
    required String pickupCode,
  }) async {
    try {
      final querySnapshot = await FirebaseService.ordersCollection
          .where('storeId', isEqualTo: storeId)
          .where('pickupCode', isEqualTo: pickupCode.toUpperCase())
          .where('status', isEqualTo: AppConstants.orderStatusPaid)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return OrderModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error validating pickup code: $e');
      return null;
    }
  }
}

