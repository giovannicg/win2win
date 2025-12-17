import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mystery_bag_model.dart';
import 'firebase_service.dart';

class MysteryBagService {
  // Crear nueva bolsa sorpresa
  Future<String?> createMysteryBag({
    required String storeId,
    required String name,
    required String description,
    required String category,
    required double originalPrice,
    required double salePrice,
    File? photoFile,
  }) async {
    try {
      String? photoUrl;
      
      if (photoFile != null) {
        final fileName = 'bag_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final ref = FirebaseService.bagPhotosRef.child(fileName);
        await ref.putFile(photoFile);
        photoUrl = await ref.getDownloadURL();
      }

      final bag = MysteryBagModel(
        id: '',
        storeId: storeId,
        name: name,
        description: description,
        category: category,
        originalPrice: originalPrice,
        salePrice: salePrice,
        photoUrl: photoUrl,
        createdAt: DateTime.now(),
      );

      final docRef =
          await FirebaseService.mysteryBagsCollection.add(bag.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating mystery bag: $e');
      return null;
    }
  }

  // Actualizar bolsa sorpresa
  Future<bool> updateMysteryBag({
    required String bagId,
    String? name,
    String? description,
    String? category,
    double? originalPrice,
    double? salePrice,
    String? photoUrl,
    bool? active,
  }) async {
    try {
      final Map<String, dynamic> updates = {};

      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (category != null) updates['category'] = category;
      if (originalPrice != null) updates['originalPrice'] = originalPrice;
      if (salePrice != null) updates['salePrice'] = salePrice;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;
      if (active != null) updates['active'] = active;

      updates['updatedAt'] = Timestamp.now();

      await FirebaseService.mysteryBagsCollection.doc(bagId).update(updates);
      return true;
    } catch (e) {
      print('Error updating mystery bag: $e');
      return false;
    }
  }

  // Eliminar bolsa sorpresa
  Future<bool> deleteMysteryBag(String bagId) async {
    try {
      await FirebaseService.mysteryBagsCollection.doc(bagId).delete();
      return true;
    } catch (e) {
      print('Error deleting mystery bag: $e');
      return false;
    }
  }

  // Obtener todas las bolsas de una tienda
  Future<List<MysteryBagModel>> getBagsByStore(String storeId) async {
    try {
      final snapshot = await FirebaseService.mysteryBagsCollection
          .where('storeId', isEqualTo: storeId)
          .where('active', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => MysteryBagModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting bags by store: $e');
      return [];
    }
  }

  // Obtener bolsa por ID
  Future<MysteryBagModel?> getMysteryBagById(String bagId) async {
    try {
      final doc =
          await FirebaseService.mysteryBagsCollection.doc(bagId).get();
      if (doc.exists) {
        return MysteryBagModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting mystery bag: $e');
      return null;
    }
  }

  // Obtener bolsas de una tienda
  Stream<List<MysteryBagModel>> streamStoreBags(String storeId) {
    return FirebaseService.mysteryBagsCollection
        .where('storeId', isEqualTo: storeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MysteryBagModel.fromFirestore(doc))
            .toList());
  }

  // Obtener bolsas activas de una tienda
  Stream<List<MysteryBagModel>> streamActiveStoreBags(String storeId) {
    return FirebaseService.mysteryBagsCollection
        .where('storeId', isEqualTo: storeId)
        .where('active', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MysteryBagModel.fromFirestore(doc))
            .toList());
  }
}

