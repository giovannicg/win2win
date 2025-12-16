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
  static const double defaultSearchRadius = 10.0; // kilómetros
  static const int geohashPrecision = 9;
  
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

