import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:win2win/models/store_model.dart';
import 'package:win2win/models/mystery_bag_model.dart';
import 'package:win2win/models/daily_stock_model.dart';

/// Fixtures de datos de prueba para testing
class TestFixtures {
  // Coordenadas reales de Cyrano (Av. Portugal y Los Shyris, Quito)
  static const double testLatitude = -0.1813678;
  static const double testLongitude = -78.4810982;

  /// Store de prueba: Cyrano
  static StoreModel createTestStore({
    String id = 'test_store_1',
    String ownerId = 'test_owner_1',
    String name = 'Cyrano Café & Bistro',
    double? latitude,
    double? longitude,
    bool active = true,
    bool verified = true,
  }) {
    final lat = latitude ?? testLatitude;
    final lng = longitude ?? testLongitude;
    final location = GeoFirePoint(GeoPoint(lat, lng));

    return StoreModel(
      id: id,
      ownerId: ownerId,
      name: name,
      description: 'Café y bistro de prueba',
      category: 'Cafetería',
      address: 'Av. Portugal N34-445 y, Quito 170135',
      phone: '+593-2-333-4567',
      email: 'test@cyrano.ec',
      location: GeoPoint(lat, lng),
      geohash: location.geohash,
      photos: [
        'https://example.com/photo1.jpg',
        'https://example.com/photo2.jpg',
      ],
      schedule: {
        'monday': '07:00-22:00',
        'tuesday': '07:00-22:00',
        'wednesday': '07:00-22:00',
        'thursday': '07:00-22:00',
        'friday': '07:00-23:00',
        'saturday': '08:00-23:00',
        'sunday': '08:00-21:00',
      },
      pickupWindow: '18:00-20:00',
      active: active,
      verified: verified,
      createdAt: DateTime(2024, 1, 1),
    );
  }

  /// Mystery Bag de prueba
  static MysteryBagModel createTestBag({
    String id = 'test_bag_1',
    String storeId = 'test_store_1',
    String name = 'Bolsa Sorpresa de Panadería',
    String category = 'Panadería',
    double originalPrice = 12.00,
    double salePrice = 4.50,
    bool active = true,
  }) {
    return MysteryBagModel(
      id: id,
      storeId: storeId,
      name: name,
      description: 'Selección de panes artesanales y pasteles del día',
      category: category,
      originalPrice: originalPrice,
      salePrice: salePrice,
      photoUrl: 'https://example.com/bag.jpg',
      active: active,
      createdAt: DateTime(2024, 1, 1),
    );
  }

  /// Daily Stock de prueba
  static DailyStockModel createTestStock({
    String id = 'test_stock_1',
    String bagId = 'test_bag_1',
    String storeId = 'test_store_1',
    DateTime? date,
    int totalQuantity = 10,
    int availableQuantity = 5,
    String pickupWindow = '18:00-20:00',
    bool active = true,
  }) {
    final stockDate = date ?? DateTime.now();
    final midnight = DateTime(stockDate.year, stockDate.month, stockDate.day);

    return DailyStockModel(
      id: id,
      bagId: bagId,
      storeId: storeId,
      date: midnight,
      totalQuantity: totalQuantity,
      availableQuantity: availableQuantity,
      pickupWindow: pickupWindow,
      active: active,
      createdAt: DateTime(2024, 1, 1),
    );
  }

  /// Lista de múltiples stores para testing de búsqueda
  static List<StoreModel> createMultipleStores({int count = 5}) {
    return List.generate(count, (index) {
      // Variar ubicaciones alrededor de Quito
      final latOffset = (index - 2) * 0.01; // ~1 km de diferencia
      final lngOffset = (index - 2) * 0.01;

      return createTestStore(
        id: 'test_store_$index',
        name: 'Test Store $index',
        latitude: testLatitude + latOffset,
        longitude: testLongitude + lngOffset,
        active: true,
        verified: index % 2 == 0, // Algunos verificados, otros no
      );
    });
  }

  /// Lista de múltiples bags para una tienda
  static List<MysteryBagModel> createMultipleBags({
    String storeId = 'test_store_1',
    int count = 3,
  }) {
    final categories = ['Panadería', 'Cafetería', 'Pastelería'];
    final names = [
      'Bolsa de Panadería',
      'Bolsa de Cafetería',
      'Bolsa de Pastelería',
    ];

    return List.generate(count, (index) {
      return createTestBag(
        id: 'test_bag_$index',
        storeId: storeId,
        name: names[index % names.length],
        category: categories[index % categories.length],
        originalPrice: 10.0 + (index * 2),
        salePrice: 4.0 + (index * 0.5),
      );
    });
  }

  /// Stock para múltiples bags
  static List<DailyStockModel> createMultipleStocks({
    String storeId = 'test_store_1',
    List<String>? bagIds,
    DateTime? date,
  }) {
    final ids = bagIds ?? ['test_bag_0', 'test_bag_1', 'test_bag_2'];

    return List.generate(ids.length, (index) {
      return createTestStock(
        id: 'test_stock_$index',
        bagId: ids[index],
        storeId: storeId,
        date: date,
        totalQuantity: 5 + index,
        availableQuantity: 3 + index,
      );
    });
  }
}

