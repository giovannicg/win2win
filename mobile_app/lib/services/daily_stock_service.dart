import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/daily_stock_model.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';
import 'firebase_service.dart';

class DailyStockService {
  // Crear/actualizar stock diario
  Future<String?> setDailyStock({
    required String bagId,
    required String storeId,
    required int quantity,
    String? pickupWindow,
  }) async {
    try {
      final today = DateHelper.getTodayMidnight();

      // Buscar si ya existe stock para hoy
      final existingQuery = await FirebaseService.dailyStockCollection
          .where('bagId', isEqualTo: bagId)
          .where('storeId', isEqualTo: storeId)
          .where('date', isEqualTo: Timestamp.fromDate(today))
          .limit(1)
          .get();

      if (existingQuery.docs.isNotEmpty) {
        // Actualizar existente
        final docId = existingQuery.docs.first.id;
        await FirebaseService.dailyStockCollection.doc(docId).update({
          'totalQuantity': quantity,
          'availableQuantity': quantity,
          'pickupWindow': pickupWindow ?? AppConstants.defaultPickupWindow,
          'active': true,
          'updatedAt': Timestamp.now(),
        });
        return docId;
      } else {
        // Crear nuevo
        final stock = DailyStockModel(
          id: '',
          bagId: bagId,
          storeId: storeId,
          date: today,
          totalQuantity: quantity,
          availableQuantity: quantity,
          pickupWindow: pickupWindow ?? AppConstants.defaultPickupWindow,
          createdAt: DateTime.now(),
        );

        final docRef =
            await FirebaseService.dailyStockCollection.add(stock.toMap());
        return docRef.id;
      }
    } catch (e) {
      print('Error setting daily stock: $e');
      return null;
    }
  }

  // Desactivar stock diario
  Future<bool> deactivateDailyStock(String stockId) async {
    try {
      await FirebaseService.dailyStockCollection.doc(stockId).update({
        'active': false,
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error deactivating daily stock: $e');
      return false;
    }
  }

  // Decrementar stock disponible (con transacción para evitar overselling)
  Future<bool> decrementStock(String stockId, int quantity) async {
    try {
      final docRef = FirebaseService.dailyStockCollection.doc(stockId);

      return await FirebaseService.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);

        if (!snapshot.exists) {
          throw Exception('Stock not found');
        }

        final data = snapshot.data() as Map<String, dynamic>;
        final currentAvailable = data['availableQuantity'] as int;

        if (currentAvailable < quantity) {
          throw Exception('Insufficient stock');
        }

        transaction.update(docRef, {
          'availableQuantity': currentAvailable - quantity,
          'updatedAt': Timestamp.now(),
        });

        return true;
      });
    } catch (e) {
      print('Error decrementing stock: $e');
      return false;
    }
  }

  // Incrementar stock disponible (para cancelaciones)
  Future<bool> incrementStock(String stockId, int quantity) async {
    try {
      final docRef = FirebaseService.dailyStockCollection.doc(stockId);

      return await FirebaseService.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);

        if (!snapshot.exists) {
          throw Exception('Stock not found');
        }

        final data = snapshot.data() as Map<String, dynamic>;
        final currentAvailable = data['availableQuantity'] as int;
        final totalQuantity = data['totalQuantity'] as int;

        final newAvailable = currentAvailable + quantity;

        if (newAvailable > totalQuantity) {
          throw Exception('Cannot exceed total quantity');
        }

        transaction.update(docRef, {
          'availableQuantity': newAvailable,
          'updatedAt': Timestamp.now(),
        });

        return true;
      });
    } catch (e) {
      print('Error incrementing stock: $e');
      return false;
    }
  }

  // Obtener stock de hoy para una bolsa
  Future<DailyStockModel?> getTodayStock(String bagId) async {
    try {
      final today = DateHelper.getTodayMidnight();

      final querySnapshot = await FirebaseService.dailyStockCollection
          .where('bagId', isEqualTo: bagId)
          .where('date', isEqualTo: Timestamp.fromDate(today))
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return DailyStockModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error getting today stock: $e');
      return null;
    }
  }

  // Stream de stock diario de una tienda
  Stream<List<DailyStockModel>> streamStoreStockToday(String storeId) {
    final today = DateHelper.getTodayMidnight();

    return FirebaseService.dailyStockCollection
        .where('storeId', isEqualTo: storeId)
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .where('active', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DailyStockModel.fromFirestore(doc))
            .toList());
  }

  // Stream de stock disponible de una tienda (para clientes)
  Stream<List<DailyStockModel>> streamAvailableStockToday(String storeId) {
    final today = DateHelper.getTodayMidnight();

    return FirebaseService.dailyStockCollection
        .where('storeId', isEqualTo: storeId)
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .where('active', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DailyStockModel.fromFirestore(doc))
            .where((stock) => stock.availableQuantity > 0)
            .toList());
  }

  // Desactivar stock
  Future<bool> deactivateStock(String stockId) async {
    try {
      await FirebaseService.dailyStockCollection.doc(stockId).update({
        'active': false,
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error deactivating stock: $e');
      return false;
    }
  }
}

