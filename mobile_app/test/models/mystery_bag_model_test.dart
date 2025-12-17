import 'package:flutter_test/flutter_test.dart';
import '../fixtures/test_fixtures.dart';

void main() {
  group('MysteryBagModel', () {
    test('crea una bolsa válida con datos de prueba', () {
      final bag = TestFixtures.createTestBag();

      expect(bag.id, equals('test_bag_1'));
      expect(bag.storeId, equals('test_store_1'));
      expect(bag.name, equals('Bolsa Sorpresa de Panadería'));
      expect(bag.category, equals('Panadería'));
      expect(bag.active, isTrue);
    });

    test('precios son válidos y el descuento es correcto', () {
      final bag = TestFixtures.createTestBag(
        originalPrice: 12.00,
        salePrice: 4.00,
      );

      expect(bag.originalPrice, greaterThan(bag.salePrice));
      expect(bag.salePrice, greaterThan(0));

      // Calcular descuento
      final discount = ((bag.originalPrice - bag.salePrice) / bag.originalPrice) * 100;
      expect(discount, greaterThan(0));
      expect(discount, lessThanOrEqualTo(100));
    });

    test('toMap() convierte correctamente a Map', () {
      final bag = TestFixtures.createTestBag();
      final map = bag.toMap();

      expect(map, isA<Map<String, dynamic>>());
      expect(map['name'], equals('Bolsa Sorpresa de Panadería'));
      expect(map['storeId'], equals('test_store_1'));
      expect(map['originalPrice'], equals(12.00));
      expect(map['salePrice'], equals(4.50));
      expect(map['category'], equals('Panadería'));
    });

    test('crea múltiples bolsas con diferentes categorías', () {
      final bags = TestFixtures.createMultipleBags(count: 3);

      expect(bags.length, equals(3));

      // Verificar que tienen categorías variadas
      final categories = bags.map((bag) => bag.category).toSet();
      expect(categories.length, greaterThan(1));
    });

    test('precio de venta es siempre menor al original', () {
      final bags = TestFixtures.createMultipleBags(count: 5);

      for (final bag in bags) {
        expect(bag.salePrice, lessThan(bag.originalPrice));
      }
    });
  });
}

