import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../utils/constants.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Referencias a colecciones
  static CollectionReference get usersCollection =>
      _firestore.collection(FirestoreCollections.users);
  
  static CollectionReference get storesCollection =>
      _firestore.collection(FirestoreCollections.stores);
  
  static CollectionReference get mysteryBagsCollection =>
      _firestore.collection(FirestoreCollections.mysteryBags);
  
  static CollectionReference get dailyStockCollection =>
      _firestore.collection(FirestoreCollections.dailyStock);
  
  static CollectionReference get ordersCollection =>
      _firestore.collection(FirestoreCollections.orders);

  // Referencias a Storage
  static Reference get storePhotosRef =>
      _storage.ref().child(StorageRefs.storePhotos);
  
  static Reference get bagPhotosRef =>
      _storage.ref().child(StorageRefs.bagPhotos);
  
  static Reference get userPhotosRef =>
      _storage.ref().child(StorageRefs.userPhotos);

  // Habilitar persistencia offline
  // Nota: En Firebase 4.x, la persistencia está habilitada por defecto en móvil
  static Future<void> enablePersistence() async {
    try {
      // La persistencia ya está habilitada por defecto en Android/iOS
      // Solo se necesita configurar explícitamente en web
      if (kIsWeb) { 
        await _firestore.enablePersistence();
      }
    } catch (e) {
      print('Error enabling Firestore persistence: $e');
    }
  }

  // Ejecutar transacción
  static Future<T> runTransaction<T>(
    Future<T> Function(Transaction) transactionHandler,
  ) async {
    return await _firestore.runTransaction(transactionHandler);
  }

  // Batch write
  static WriteBatch batch() {
    return _firestore.batch();
  }
}

