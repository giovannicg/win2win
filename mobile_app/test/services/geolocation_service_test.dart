import 'package:flutter_test/flutter_test.dart';
import 'package:win2win/services/geolocation_service.dart';
import '../fixtures/test_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GeolocationService', () {
    late GeolocationService geoService;

    setUp(() {
      geoService = GeolocationService();
    });

    group('calculateDistance', () {
      test('calcula correctamente la distancia entre dos puntos', () {
        // Quito Centro a Av. Portugal (aproximadamente 5-6 km)
        final distance = geoService.calculateDistance(
          lat1: -0.2206, // Plaza Grande
          lon1: -78.5128,
          lat2: TestFixtures.testLatitude, // Av. Portugal
          lon2: TestFixtures.testLongitude,
        );

        // Debe ser aproximadamente 5-6 km
        expect(distance, greaterThan(5.0));
        expect(distance, lessThan(6.0));
      });

      test('distancia entre el mismo punto es 0', () {
        final distance = geoService.calculateDistance(
          lat1: TestFixtures.testLatitude,
          lon1: TestFixtures.testLongitude,
          lat2: TestFixtures.testLatitude,
          lon2: TestFixtures.testLongitude,
        );

        expect(distance, equals(0.0));
      });

      test('calcula distancia correcta entre puntos muy cercanos', () {
        // Dos puntos a ~100 metros de distancia (usando coordenadas reales de Cyrano)
        final distance = geoService.calculateDistance(
          lat1: TestFixtures.testLatitude,
          lon1: TestFixtures.testLongitude,
          lat2: TestFixtures.testLatitude - 0.001, // ~110 metros al sur
          lon2: TestFixtures.testLongitude,
        );

        // Debe ser aproximadamente 0.11 km (110 metros)
        expect(distance, greaterThan(0.10));
        expect(distance, lessThan(0.12));
      });
    });

    // NOTA: Los tests de SharedPreferences requieren mocking
    // Se omiten en esta versión básica para mantener los tests unitarios puros
    // TODO: Agregar tests de integración con mocks de SharedPreferences
  });
}

