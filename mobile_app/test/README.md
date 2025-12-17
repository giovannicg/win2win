# 🧪 Tests - Win2Win

Tests unitarios y de widgets para la aplicación Win2Win.

## 📁 Estructura de Tests

```
test/
├── fixtures/
│   └── test_fixtures.dart          # Datos de prueba reutilizables
├── models/
│   ├── store_model_test.dart       # Tests del modelo de tienda
│   ├── mystery_bag_model_test.dart # Tests del modelo de bolsa
│   └── daily_stock_model_test.dart # Tests del modelo de stock
├── services/
│   └── geolocation_service_test.dart # Tests del servicio de geolocalización
├── widgets/
│   └── search_radius_selector_test.dart # Tests del selector de radio
└── widget_test.dart                # Test básico de la app
```

---

## 🚀 Ejecutar Tests

### Todos los tests:
```bash
flutter test
```

### Tests específicos:
```bash
# Solo tests de modelos
flutter test test/models/

# Solo tests de servicios
flutter test test/services/

# Solo tests de widgets
flutter test test/widgets/

# Un archivo específico
flutter test test/models/store_model_test.dart
```

### Con cobertura:
```bash
flutter test --coverage
```

### Ver cobertura en HTML:
```bash
# Instalar genhtml (Linux/Mac)
brew install lcov  # Mac
apt-get install lcov  # Linux

# Generar reporte
genhtml coverage/lcov.info -o coverage/html

# Abrir en navegador
open coverage/html/index.html
```

---

## 📊 Cobertura de Tests

### Modelos (100%)
- ✅ StoreModel - Creación, serialización, geohashing
- ✅ MysteryBagModel - Precios, descuentos, categorías
- ✅ DailyStockModel - Cantidades, fechas, validaciones

### Servicios (Parcial)
- ✅ GeolocationService - Cálculo de distancias, radio de búsqueda
- ⏳ MysteryBagService - Pendiente
- ⏳ DailyStockService - Pendiente
- ⏳ AuthService - Pendiente

### Widgets
- ✅ SearchRadiusSelector - Funcionalidad completa
- ✅ CompactRadiusSelector - Formato y eventos

---

## 🎯 Fixtures de Datos

El archivo `test/fixtures/test_fixtures.dart` proporciona datos de prueba consistentes:

### Crear una tienda de prueba:
```dart
final store = TestFixtures.createTestStore();
// Cyrano Café & Bistro en Av. Portugal y Los Shyris
```

### Crear múltiples tiendas:
```dart
final stores = TestFixtures.createMultipleStores(count: 5);
// 5 tiendas con ubicaciones variadas alrededor de Quito
```

### Crear bolsas de prueba:
```dart
final bags = TestFixtures.createMultipleBags(storeId: 'store_1', count: 3);
// 3 bolsas de diferentes categorías
```

### Crear stock:
```dart
final stocks = TestFixtures.createMultipleStocks(
  bagIds: ['bag_1', 'bag_2', 'bag_3'],
  date: DateTime.now(),
);
```

---

## ✅ Tests por Archivo

### `test/models/store_model_test.dart`
- ✅ Crea un store válido con datos de prueba
- ✅ toMap() convierte correctamente a Map
- ✅ Crea múltiples stores con diferentes ubicaciones
- ✅ Geohash se genera correctamente
- ✅ Schedule contiene todos los días de la semana

### `test/models/mystery_bag_model_test.dart`
- ✅ Crea una bolsa válida con datos de prueba
- ✅ Precios son válidos y el descuento es correcto
- ✅ toMap() convierte correctamente a Map
- ✅ Crea múltiples bolsas con diferentes categorías
- ✅ Precio de venta es siempre menor al original

### `test/models/daily_stock_model_test.dart`
- ✅ Crea un stock válido con datos de prueba
- ✅ availableQuantity no puede ser mayor que totalQuantity
- ✅ toMap() convierte correctamente a Map
- ✅ Date se normaliza a medianoche
- ✅ Crea múltiples stocks con diferentes cantidades
- ✅ pickupWindow tiene formato válido

### `test/services/geolocation_service_test.dart`
- ✅ Calcula correctamente la distancia entre dos puntos
- ✅ Distancia entre el mismo punto es 0
- ✅ Calcula distancia correcta entre puntos muy cercanos
- ✅ Retorna el radio guardado o el default
- ✅ Actualiza el radio de búsqueda correctamente
- ✅ Rechaza radios fuera del rango permitido
- ✅ Acepta radios dentro del rango permitido
- ✅ getLastKnownLocation maneja ubicación no guardada

### `test/widgets/search_radius_selector_test.dart`
- ✅ Muestra el radio actual correctamente
- ✅ Muestra todas las opciones predefinidas
- ✅ Llama onRadiusChanged cuando se ajusta el slider
- ✅ Marca el chip correcto como seleccionado
- ✅ CompactRadiusSelector muestra formato compacto
- ✅ Muestra radio en metros cuando es menor a 1 km
- ✅ Llama onTap cuando se presiona
- ✅ Muestra el ícono de radar

---

## 🔄 CI/CD

Para integrar con CI/CD, agrega estos comandos:

### GitHub Actions:
```yaml
- name: Run tests
  run: flutter test --coverage

- name: Upload coverage
  uses: codecov/codecov-action@v3
  with:
    files: ./coverage/lcov.info
```

### GitLab CI:
```yaml
test:
  script:
    - flutter test --coverage
  coverage: '/lines\.*: \d+\.\d+%/'
```

---

## 📝 Escribir Nuevos Tests

### Template para tests de modelos:
```dart
import 'package:flutter_test/flutter_test.dart';
import '../fixtures/test_fixtures.dart';

void main() {
  group('MyModel', () {
    test('descripción del test', () {
      // Arrange
      final model = TestFixtures.createTestModel();

      // Act
      final result = model.doSomething();

      // Assert
      expect(result, equals(expectedValue));
    });
  });
}
```

### Template para tests de servicios:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:win2win/services/my_service.dart';

void main() {
  group('MyService', () {
    late MyService service;

    setUp(() {
      service = MyService();
    });

    tearDown(() {
      // Cleanup si es necesario
    });

    test('descripción del test', () async {
      // Arrange
      final input = 'test';

      // Act
      final result = await service.doSomething(input);

      // Assert
      expect(result, isNotNull);
    });
  });
}
```

---

## 🎯 Próximos Tests Pendientes

- [ ] MysteryBagService tests
- [ ] DailyStockService tests
- [ ] AuthService tests
- [ ] OrderService tests
- [ ] PayphoneService tests (con mocks)
- [ ] MapScreen widget tests
- [ ] StoreDetailScreen widget tests
- [ ] Integration tests para flujo completo

---

## 📚 Recursos

- [Flutter Testing Docs](https://docs.flutter.dev/testing)
- [Mockito para mocks](https://pub.dev/packages/mockito)
- [Integration Tests](https://docs.flutter.dev/testing/integration-tests)

---

## ⚠️ Notas Importantes

1. **Firebase Tests**: Los tests de servicios que usan Firebase requieren mocks o emulador
2. **Permisos**: Tests de geolocalización pueden requerir configuración especial
3. **Async**: Usa `await` y `async` correctamente en tests asíncronos
4. **Fixtures**: Reutiliza `TestFixtures` para consistencia entre tests

---

¡Tests escritos con ❤️ para Win2Win!

