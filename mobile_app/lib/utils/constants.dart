class AppConstants {
  // Roles de usuario
  static const String roleClient = 'client';
  static const String roleStore = 'store';
  static const String roleAdmin = 'admin';
  
  // Estados de pedido
  static const String orderStatusPending = 'pending';
  static const String orderStatusReserved = 'reserved';
  static const String orderStatusPaid = 'paid';
  static const String orderStatusPickedUp = 'picked_up';
  static const String orderStatusCancelled = 'cancelled';
  static const String orderStatusExpired = 'expired';
  
  // Categorías de bolsas
  static const List<String> bagCategories = [
    'Panadería',
    'Restaurante',
    'Cafetería',
    'Supermercado',
    'Comida Rápida',
    'Pastelería',
    'Pizzería',
    'Sushi',
    'Comida Vegetariana',
    'Otros',
  ];
  
  // Configuración de geolocalización
  static const double defaultSearchRadius = 1.0; // kilómetros (inicial conservador)
  static const double minSearchRadius = 0.5; // mínimo 500 metros
  static const double maxSearchRadius = 10.0; // máximo 10 km
  static const int geohashPrecision = 9;
  
  // Opciones de radio de búsqueda predefinidas para el usuario
  static const List<double> searchRadiusOptions = [
    0.5,  // 500m - Muy cerca
    1.0,  // 1 km - Cerca
    2.0,  // 2 km - Normal
    5.0,  // 5 km - Amplio
    10.0, // 10 km - Muy amplio
  ];
  
  // Función para obtener el label de un radio de búsqueda
  static String getSearchRadiusLabel(double radius) {
    if ((radius - 0.5).abs() < 0.01) return 'Muy cerca (500 m)';
    if ((radius - 1.0).abs() < 0.01) return 'Cerca (1 km)';
    if ((radius - 2.0).abs() < 0.01) return 'Normal (2 km)';
    if ((radius - 5.0).abs() < 0.01) return 'Amplio (5 km)';
    if ((radius - 10.0).abs() < 0.01) return 'Muy amplio (10 km)';
    
    // Default: formato genérico
    if (radius < 1.0) {
      return '${(radius * 1000).toInt()} m';
    } else {
      return '${radius.toStringAsFixed(1)} km';
    }
  }
  
  // Configuración de pedidos
  static const int reservationTimeoutMinutes = 5;
  static const String defaultPickupWindow = '18:00-20:00';
  
  // Límites de la aplicación
  static const int maxPhotosPerStore = 5;
  static const int maxBagsPerStore = 20;
  static const int maxDailyStockQuantity = 50;
  
  // Formato de moneda
  static const String currencySymbol = '\$';
  static const String currencyCode = 'USD';
  
  // Coordenadas por defecto (Quito, Ecuador)
  static const double defaultLatitude = -0.1807;
  static const double defaultLongitude = -78.4678;
}

class FirestoreCollections {
  static const String users = 'users';
  static const String stores = 'stores';
  static const String mysteryBags = 'mystery_bags';
  static const String dailyStock = 'daily_stock';
  static const String orders = 'orders';
}

class StorageRefs {
  static const String storePhotos = 'store_photos';
  static const String bagPhotos = 'bag_photos';
  static const String userPhotos = 'user_photos';
}

