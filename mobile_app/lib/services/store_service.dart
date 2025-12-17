import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/store_model.dart';
import '../utils/constants.dart';
import 'firebase_service.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

class StoreService {
  // Crear nueva tienda
  Future<String?> createStore({
    required String ownerId,
    required String name,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required String phone,
    String? email,
    required String category,
    Map<String, String>? schedule,
    String? pickupWindow,
  }) async {
    try {
      final geohash = GeoFirePoint(
        GeoPoint(latitude, longitude),
      ).geohash;

      final store = StoreModel(
        id: '',
        ownerId: ownerId,
        name: name,
        description: description,
        address: address,
        location: GeoPoint(latitude, longitude),
        geohash: geohash,
        photos: [],
        phone: phone,
        email: email,
        category: category,
        schedule: schedule ?? _getDefaultSchedule(),
        pickupWindow: pickupWindow ?? AppConstants.defaultPickupWindow,
        createdAt: DateTime.now(),
      );

      final docRef =
          await FirebaseService.storesCollection.add(store.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating store: $e');
      return null;
    }
  }

  // Actualizar tienda
  Future<bool> updateStore({
    required String storeId,
    String? name,
    String? description,
    String? address,
    double? latitude,
    double? longitude,
    String? phone,
    String? email,
    String? category,
    Map<String, String>? schedule,
    String? pickupWindow,
    bool? active,
    bool? verified, // Solo para desarrollo/testing
  }) async {
    try {
      final Map<String, dynamic> updates = {};

      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (address != null) updates['address'] = address;
      if (phone != null) updates['phone'] = phone;
      if (email != null) updates['email'] = email;
      if (category != null) updates['category'] = category;
      if (schedule != null) updates['schedule'] = schedule;
      if (pickupWindow != null) updates['pickupWindow'] = pickupWindow;
      if (active != null) updates['active'] = active;
      if (verified != null) updates['verified'] = verified; // Solo para desarrollo

      if (latitude != null && longitude != null) {
        final geoPoint = GeoPoint(latitude, longitude);
        final geohash = GeoFirePoint(geoPoint).geohash;
        updates['location'] = geoPoint;
        updates['geohash'] = geohash;
      }

      updates['updatedAt'] = Timestamp.now();

      await FirebaseService.storesCollection.doc(storeId).update(updates);
      return true;
    } catch (e) {
      print('Error updating store: $e');
      return false;
    }
  }

  // Subir foto de tienda
  Future<String?> uploadStorePhoto({
    required String storeId,
    required File photoFile,
  }) async {
    try {
      final fileName = 'store_${storeId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseService.storePhotosRef.child(fileName);

      await ref.putFile(photoFile);
      final downloadUrl = await ref.getDownloadURL();

      // Agregar URL a la lista de fotos de la tienda
      await FirebaseService.storesCollection.doc(storeId).update({
        'photos': FieldValue.arrayUnion([downloadUrl]),
        'updatedAt': Timestamp.now(),
      });

      return downloadUrl;
    } catch (e) {
      print('Error uploading store photo: $e');
      return null;
    }
  }

  // Eliminar foto de tienda
  Future<bool> deleteStorePhoto({
    required String storeId,
    required String photoUrl,
  }) async {
    try {
      // Eliminar de Storage
      final ref = FirebaseStorage.instance.refFromURL(photoUrl);
      await ref.delete();

      // Eliminar de Firestore
      await FirebaseService.storesCollection.doc(storeId).update({
        'photos': FieldValue.arrayRemove([photoUrl]),
        'updatedAt': Timestamp.now(),
      });

      return true;
    } catch (e) {
      print('Error deleting store photo: $e');
      return false;
    }
  }

  // Obtener tienda por ID
  Future<StoreModel?> getStoreById(String storeId) async {
    try {
      final doc = await FirebaseService.storesCollection.doc(storeId).get();
      if (doc.exists) {
        return StoreModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting store: $e');
      return null;
    }
  }

  // Obtener tienda por propietario
  Future<StoreModel?> getStoreByOwnerId(String ownerId) async {
    try {
      final querySnapshot = await FirebaseService.storesCollection
          .where('ownerId', isEqualTo: ownerId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return StoreModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error getting store by owner: $e');
      return null;
    }
  }

  // Stream de tienda
  Stream<StoreModel?> streamStore(String storeId) {
    return FirebaseService.storesCollection.doc(storeId).snapshots().map(
      (doc) {
        if (doc.exists) {
          return StoreModel.fromFirestore(doc);
        }
        return null;
      },
    );
  }

  // Activar/desactivar tienda
  Future<bool> toggleStoreActive(String storeId, bool active) async {
    try {
      await FirebaseService.storesCollection.doc(storeId).update({
        'active': active,
        'updatedAt': Timestamp.now(),
      });
      return true;
    } catch (e) {
      print('Error toggling store active: $e');
      return false;
    }
  }

  Map<String, String> _getDefaultSchedule() {
    const defaultHours = '09:00-18:00';
    return {
      'monday': defaultHours,
      'tuesday': defaultHours,
      'wednesday': defaultHours,
      'thursday': defaultHours,
      'friday': defaultHours,
      'saturday': '09:00-14:00',
      'sunday': 'Cerrado',
    };
  }
}

