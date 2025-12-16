import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import '../models/store_model.dart';
import '../utils/constants.dart';
import 'firebase_service.dart';

class GeolocationService {
  // Verificar permisos de ubicación
  Future<bool> checkPermissions() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Obtener ubicación actual
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkPermissions();
      if (!hasPermission) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  // Buscar tiendas cercanas usando geohashing
  Stream<List<StoreModel>> searchNearbyStores({
    required double latitude,
    required double longitude,
    double radiusInKm = AppConstants.defaultSearchRadius,
  }) {
    final center = GeoFirePoint(GeoPoint(latitude, longitude));

    return GeoCollectionReference(FirebaseService.storesCollection)
        .subscribeWithin(
          center: center,
          radiusInKm: radiusInKm,
          field: 'geohash',
          geopointFrom: (data) =>
              (data as Map<String, dynamic>)['location'] as GeoPoint,
          strictMode: true,
        )
        .map((snapshot) {
      return snapshot
          .map((doc) {
            try {
              return StoreModel.fromFirestore(doc);
            } catch (e) {
              print('Error parsing store: $e');
              return null;
            }
          })
          .whereType<StoreModel>()
          .where((store) => store.active && store.verified)
          .toList();
    });
  }

  // Calcular distancia entre dos puntos
  double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // en km
  }

  // Abrir configuración de ubicación
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  // Stream de ubicación en tiempo real
  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100, // actualizar cada 100 metros
      ),
    );
  }
}

