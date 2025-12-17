import 'package:flutter_test/flutter_test.dart';
import '../fixtures/test_fixtures.dart';

void main() {
  group('DailyStockModel', () {
    test('crea un stock válido con datos de prueba', () {
      final stock = TestFixtures.createTestStock();

      expect(stock.id, equals('test_stock_1'));
      expect(stock.bagId, equals('test_bag_1'));
      expect(stock.storeId, equals('test_store_1'));
      expect(stock.totalQuantity, equals(10));
      expect(stock.availableQuantity, equals(5));
      expect(stock.active, isTrue);
    });

    test('availableQuantity no puede ser mayor que totalQuantity', () {
      final stock = TestFixtures.createTestStock(
        totalQuantity: 10,
        availableQuantity: 5,
      );

      expect(stock.availableQuantity, lessThanOrEqualTo(stock.totalQuantity));
    });

    test('toMap() convierte correctamente a Map', () {
      final stock = TestFixtures.createTestStock();
      final map = stock.toMap();

      expect(map, isA<Map<String, dynamic>>());
      expect(map['bagId'], equals('test_bag_1'));
      expect(map['storeId'], equals('test_store_1'));
      expect(map['totalQuantity'], equals(10));
      expect(map['availableQuantity'], equals(5));
      expect(map['pickupWindow'], equals('18:00-20:00'));
    });

    test('date se normaliza a medianoche', () {
      final now = DateTime.now();
      final stock = TestFixtures.createTestStock(date: now);

      // Debe ser medianoche del día especificado
      expect(stock.date.hour, equals(0));
      expect(stock.date.minute, equals(0));
      expect(stock.date.second, equals(0));
      expect(stock.date.millisecond, equals(0));
    });

    test('crea múltiples stocks con diferentes cantidades', () {
      final stocks = TestFixtures.createMultipleStocks();

      expect(stocks.length, equals(3));

      // Verificar que tienen cantidades diferentes
      for (int i = 0; i < stocks.length; i++) {
        expect(stocks[i].totalQuantity, equals(5 + i));
        expect(stocks[i].availableQuantity, equals(3 + i));
      }
    });

    test('pickupWindow tiene formato válido', () {
      final stock = TestFixtures.createTestStock(
        pickupWindow: '18:00-20:00',
      );

      expect(stock.pickupWindow, matches(RegExp(r'\d{2}:\d{2}-\d{2}:\d{2}')));
    });
  });
}

