import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class UserPreferencesService {
  static const String _keySearchRadius = 'search_radius';
  static const String _keyLastLatitude = 'last_latitude';
  static const String _keyLastLongitude = 'last_longitude';
  static const String _keyNotificationsEnabled = 'notifications_enabled';

  // Obtener el radio de búsqueda guardado
  Future<double> getSearchRadius() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_keySearchRadius) ??
          AppConstants.defaultSearchRadius;
    } catch (e) {
      print('Error getting search radius: $e');
      return AppConstants.defaultSearchRadius;
    }
  }

  // Guardar el radio de búsqueda
  Future<bool> setSearchRadius(double radius) async {
    try {
      if (radius < AppConstants.minSearchRadius ||
          radius > AppConstants.maxSearchRadius) {
        return false;
      }

      final prefs = await SharedPreferences.getInstance();
      return await prefs.setDouble(_keySearchRadius, radius);
    } catch (e) {
      print('Error setting search radius: $e');
      return false;
    }
  }

  // Guardar última ubicación conocida
  Future<bool> saveLastLocation(double latitude, double longitude) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_keyLastLatitude, latitude);
      await prefs.setDouble(_keyLastLongitude, longitude);
      return true;
    } catch (e) {
      print('Error saving last location: $e');
      return false;
    }
  }

  // Obtener última ubicación conocida
  Future<Map<String, double>?> getLastLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble(_keyLastLatitude);
      final lng = prefs.getDouble(_keyLastLongitude);

      if (lat != null && lng != null) {
        return {'latitude': lat, 'longitude': lng};
      }
      return null;
    } catch (e) {
      print('Error getting last location: $e');
      return null;
    }
  }

  // Configuración de notificaciones
  Future<bool> getNotificationsEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyNotificationsEnabled) ?? true;
    } catch (e) {
      print('Error getting notifications setting: $e');
      return true;
    }
  }

  Future<bool> setNotificationsEnabled(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setBool(_keyNotificationsEnabled, enabled);
    } catch (e) {
      print('Error setting notifications: $e');
      return false;
    }
  }

  // Limpiar todas las preferencias
  Future<bool> clearAllPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.clear();
    } catch (e) {
      print('Error clearing preferences: $e');
      return false;
    }
  }
}

