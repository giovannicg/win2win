import 'package:flutter_test/flutter_test.dart';
import '../fixtures/test_fixtures.dart';

void main() {
  group('StoreModel', () {
    test('crea un store válido con datos de prueba', () {
      final store = TestFixtures.createTestStore();

      expect(store.id, equals('test_store_1'));
      expect(store.name, equals('Cyrano Café & Bistro'));
      expect(store.active, isTrue);
      expect(store.verified, isTrue);
      expect(store.location.latitude, equals(TestFixtures.testLatitude));
      expect(store.location.longitude, equals(TestFixtures.testLongitude));
    });

    test('toMap() convierte correctamente a Map', () {
      final store = TestFixtures.createTestStore();
      final map = store.toMap();

      expect(map, isA<Map<String, dynamic>>());
      expect(map['name'], equals('Cyrano Café & Bistro'));
      expect(map['active'], isTrue);
      expect(map['verified'], isTrue);
      expect(map['category'], equals('Cafetería'));
      expect(map['pickupWindow'], equals('18:00-20:00'));
    });

    test('crea múltiples stores con diferentes ubicaciones', () {
      final stores = TestFixtures.createMultipleStores(count: 5);

      expect(stores.length, equals(5));

      // Verificar que tienen ubicaciones diferentes
      for (int i = 0; i < stores.length - 1; i++) {
        expect(
          stores[i].location.latitude,
          isNot(equals(stores[i + 1].location.latitude)),
        );
      }
    });

    test('geohash se genera correctamente', () {
      final store = TestFixtures.createTestStore();

      expect(store.geohash, isNotEmpty);
      expect(store.geohash.length, greaterThan(5));
    });

    test('schedule contiene todos los días de la semana', () {
      final store = TestFixtures.createTestStore();

      expect(store.schedule, contains('monday'));
      expect(store.schedule, contains('tuesday'));
      expect(store.schedule, contains('wednesday'));
      expect(store.schedule, contains('thursday'));
      expect(store.schedule, contains('friday'));
      expect(store.schedule, contains('saturday'));
      expect(store.schedule, contains('sunday'));
    });
  });
}

