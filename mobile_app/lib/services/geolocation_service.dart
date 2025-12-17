import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import '../models/store_model.dart';
import 'firebase_service.dart';
import 'user_preferences_service.dart';

class GeolocationService {
  final UserPreferencesService _prefsService = UserPreferencesService();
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

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      // Guardar última ubicación conocida
      await _prefsService.saveLastLocation(
        position.latitude,
        position.longitude,
      );
      
      return position;
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  // Obtener última ubicación guardada (útil para inicio rápido)
  Future<Position?> getLastKnownLocation() async {
    try {
      final lastLocation = await _prefsService.getLastLocation();
      if (lastLocation != null) {
        // Crear Position desde los datos guardados
        return Position(
          latitude: lastLocation['latitude']!,
          longitude: lastLocation['longitude']!,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      }
      return null;
    } catch (e) {
      print('Error getting last known location: $e');
      return null;
    }
  }

  // Buscar tiendas cercanas usando geohashing
  Stream<List<StoreModel>> searchNearbyStores({
    required double latitude,
    required double longitude,
    double? radiusInKm,
  }) async* {
    // Usar radio guardado por el usuario o el default
    final effectiveRadius = radiusInKm ?? await _prefsService.getSearchRadius();
    
    final center = GeoFirePoint(GeoPoint(latitude, longitude));

    yield* GeoCollectionReference(FirebaseService.storesCollection)
        .subscribeWithin(
          center: center,
          radiusInKm: effectiveRadius,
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

  // Buscar tiendas cercanas con stock disponible HOY
  Stream<List<StoreModel>> searchNearbyStoresWithStock({
    required double latitude,
    required double longitude,
    double? radiusInKm,
  }) async* {
    // Usar radio guardado por el usuario o el default
    final effectiveRadius = radiusInKm ?? await _prefsService.getSearchRadius();
    
    print('🔍 Buscando tiendas cercanas...');
    print('📍 Ubicación: ($latitude, $longitude)');
    print('📏 Radio de búsqueda: ${effectiveRadius} km');
    
    final center = GeoFirePoint(GeoPoint(latitude, longitude));
    final today = DateTime.now();
    // Crear timestamp de medianoche de hoy
    final todayMidnight = DateTime(today.year, today.month, today.day);
    final todayTimestamp = Timestamp.fromDate(todayMidnight);
    
    print('📅 Fecha de hoy (midnight): ${todayMidnight.toString()}');
    print('📅 Timestamp: ${todayTimestamp.toString()}');

    // DIAGNÓSTICO: Buscar todas las tiendas para verificar que existen
    try {
      final allStores = await FirebaseService.storesCollection
          .where('active', isEqualTo: true)
          .limit(10)
          .get();
      print('🔍 DIAGNÓSTICO: Total de tiendas activas en Firestore: ${allStores.docs.length}');
      for (var doc in allStores.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final storeLocation = data['location'] as GeoPoint?;
        if (storeLocation != null) {
          final distance = calculateDistance(
            lat1: latitude,
            lon1: longitude,
            lat2: storeLocation.latitude,
            lon2: storeLocation.longitude,
          );
          print('  📍 ${data['name'] ?? 'Sin nombre'}:');
          print('    - ID: ${doc.id}');
          print('    - Ubicación: (${storeLocation.latitude}, ${storeLocation.longitude})');
          print('    - Distancia: ${distance.toStringAsFixed(2)} km');
          print('    - Geohash: ${data['geohash'] ?? 'N/A'}');
          print('    - Verificada: ${data['verified'] ?? false}');
          print('    - Activa: ${data['active'] ?? false}');
        }
      }
    } catch (e) {
      print('⚠️ Error en diagnóstico: $e');
    }

    print('🌐 Iniciando búsqueda geoespacial...');
    print('   - Centro: ($latitude, $longitude)');
    print('   - Radio: ${effectiveRadius} km');
    print('   - Geohash del centro: ${center.geohash}');
    
    yield* GeoCollectionReference(FirebaseService.storesCollection)
        .subscribeWithin(
          center: center,
          radiusInKm: effectiveRadius,
          field: 'geohash',
          geopointFrom: (data) {
            final location = (data as Map<String, dynamic>)['location'];
            if (location == null) {
              print('⚠️ Documento sin campo location');
              return GeoPoint(0, 0);
            }
            return location as GeoPoint;
          },
          strictMode: false, // Cambiar a false para ser menos estricto
        )
        .asyncMap((storeSnapshots) async {
      print('🏪 Tiendas encontradas en el radio: ${storeSnapshots.length}');
      
      // Si no encuentra tiendas con geohash, intentar búsqueda alternativa
      List<QueryDocumentSnapshot> finalStoreSnapshots = List.from(storeSnapshots);
      
      if (storeSnapshots.isEmpty) {
        print('⚠️ Búsqueda geoespacial no encontró tiendas, intentando búsqueda alternativa...');
        try {
          // Buscar todas las tiendas activas y verificadas, luego filtrar por distancia
          final allStores = await FirebaseService.storesCollection
              .where('active', isEqualTo: true)
              .where('verified', isEqualTo: true)
              .get();
          
          print('🔍 Búsqueda alternativa: ${allStores.docs.length} tiendas activas y verificadas');
          
          for (var doc in allStores.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final storeLocation = data['location'] as GeoPoint?;
            if (storeLocation != null) {
              final distance = calculateDistance(
                lat1: latitude,
                lon1: longitude,
                lat2: storeLocation.latitude,
                lon2: storeLocation.longitude,
              );
              print('  📍 ${data['name'] ?? 'Sin nombre'}: ${distance.toStringAsFixed(2)} km');
              
              if (distance <= effectiveRadius) {
                // Agregar a la lista final
                finalStoreSnapshots.add(doc);
                print('  ✅ Agregada a resultados (distancia: ${distance.toStringAsFixed(2)} km)');
              }
            }
          }
          print('🏪 Total después de búsqueda alternativa: ${finalStoreSnapshots.length}');
        } catch (e) {
          print('❌ Error en búsqueda alternativa: $e');
        }
      }
      
      List<StoreModel> storesWithStock = [];

      for (var storeDoc in finalStoreSnapshots) {
        try {
          final store = StoreModel.fromFirestore(storeDoc);
          print('  📍 Tienda: ${store.name}');
          print('    - ID: ${store.id}');
          print('    - Activa: ${store.active}');
          print('    - Verificada: ${store.verified}');
          print('    - Ubicación: (${store.location.latitude}, ${store.location.longitude})');
          print('    - Geohash: ${store.geohash}');
          
          // Calcular distancia
          final distance = calculateDistance(
            lat1: latitude,
            lon1: longitude,
            lat2: store.location.latitude,
            lon2: store.location.longitude,
          );
          print('    - Distancia: ${distance.toStringAsFixed(2)} km');
          
          if (!store.active) {
            print('    ❌ Tienda no activa, saltando...');
            continue;
          }
          
          if (!store.verified) {
            print('    ❌ Tienda no verificada, saltando...');
            continue;
          }

          // Verificar si tiene stock disponible hoy
          print('    🔍 Verificando stock para hoy...');
          final stockQuery = await FirebaseService.dailyStockCollection
              .where('storeId', isEqualTo: store.id)
              .where('date', isEqualTo: todayTimestamp)
              .where('active', isEqualTo: true)
              .where('availableQuantity', isGreaterThan: 0)
              .limit(1)
              .get();

          print('    📦 Resultados de stock: ${stockQuery.docs.length}');
          
          if (stockQuery.docs.isNotEmpty) {
            final stockDoc = stockQuery.docs.first;
            final stockData = stockDoc.data() as Map<String, dynamic>?;
            print('    ✅ Stock encontrado:');
            print('      - Cantidad disponible: ${stockData?['availableQuantity'] ?? 'N/A'}');
            print('      - Fecha: ${stockData?['date'] ?? 'N/A'}');
            storesWithStock.add(store);
          } else {
            print('    ❌ No hay stock disponible para hoy');
            // Intentar buscar stock sin filtro de fecha para debug
            final allStock = await FirebaseService.dailyStockCollection
                .where('storeId', isEqualTo: store.id)
                .get();
            print('    🔍 Stock total en Firestore: ${allStock.docs.length} documentos');
            if (allStock.docs.isNotEmpty) {
              for (var doc in allStock.docs) {
                final data = doc.data() as Map<String, dynamic>?;
                print('      - Fecha: ${data?['date'] ?? 'N/A'}, Activo: ${data?['active'] ?? 'N/A'}, Cantidad: ${data?['availableQuantity'] ?? 'N/A'}');
              }
            }
          }
        } catch (e, stackTrace) {
          print('❌ Error processing store: $e');
          print('📍 Stack trace: $stackTrace');
        }
      }

      print('✅ Tiendas con stock encontradas: ${storesWithStock.length}');
      return storesWithStock;
    });
  }

  // Obtener radio de búsqueda actual del usuario
  Future<double> getCurrentSearchRadius() async {
    return await _prefsService.getSearchRadius();
  }

  // Actualizar radio de búsqueda
  Future<bool> updateSearchRadius(double radiusInKm) async {
    return await _prefsService.setSearchRadius(radiusInKm);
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

