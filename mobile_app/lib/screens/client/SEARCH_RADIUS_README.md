# 📍 Sistema de Radio de Búsqueda

## Configuración Actual

- **Radio inicial:** 1 km (muy cerca, conservador)
- **Rango permitido:** 0.5 km - 10 km
- **Opciones predefinidas:**
  - 500m - Muy cerca
  - 1 km - Cerca (DEFAULT)
  - 2 km - Normal
  - 5 km - Amplio
  - 10 km - Muy amplio

## Archivos Creados/Modificados

### 1. `lib/utils/constants.dart`
✅ Actualizado con:
- `defaultSearchRadius = 1.0`
- `minSearchRadius = 0.5`
- `maxSearchRadius = 10.0`
- `searchRadiusOptions` (lista de opciones)
- `searchRadiusLabels` (labels para cada opción)

### 2. `lib/services/user_preferences_service.dart`
✅ Nuevo servicio para guardar preferencias del usuario:
- `getSearchRadius()` - Obtener radio guardado
- `setSearchRadius(double)` - Guardar radio seleccionado
- `saveLastLocation()` - Guardar última ubicación
- `getLastLocation()` - Obtener última ubicación
- Usa `shared_preferences` para persistir datos

### 3. `lib/widgets/search_radius_selector.dart`
✅ Dos widgets creados:

#### `SearchRadiusSelector` (Panel completo)
- Slider para ajuste fino
- Chips para selección rápida
- Muestra distancia en m/km
- Guarda automáticamente en preferencias

#### `CompactRadiusSelector` (Botón compacto)
- Para mostrar en el mapa
- Muestra radio actual
- OnTap para expandir el panel completo

### 4. `lib/screens/client/map_example_usage.dart`
✅ Ejemplo de implementación completo mostrando:
- Cómo cargar el radio guardado
- Cómo manejar cambios de radio
- Cómo integrar con el mapa
- Posicionamiento de los widgets

## Cómo Usar

### Paso 1: En tu pantalla de mapa

```dart
import '../../widgets/search_radius_selector.dart';
import '../../services/user_preferences_service.dart';

class MyMapScreen extends StatefulWidget {
  // ...
}

class _MyMapScreenState extends State<MyMapScreen> {
  final UserPreferencesService _prefsService = UserPreferencesService();
  double _currentRadius = AppConstants.defaultSearchRadius;
  bool _showRadiusSelector = false;

  @override
  void initState() {
    super.initState();
    _loadRadius();
  }

  Future<void> _loadRadius() async {
    final radius = await _prefsService.getSearchRadius();
    setState(() => _currentRadius = radius);
  }
  
  // ...
}
```

### Paso 2: Agregar el widget compacto al Stack del mapa

```dart
Stack(
  children: [
    GoogleMap(...), // Tu mapa
    
    // Selector compacto
    Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: CompactRadiusSelector(
        currentRadius: _currentRadius,
        onTap: () {
          setState(() => _showRadiusSelector = !_showRadiusSelector);
        },
      ),
    ),
    
    // Panel expandible
    if (_showRadiusSelector)
      Positioned(
        top: 60,
        left: 16,
        right: 16,
        child: SearchRadiusSelector(
          currentRadius: _currentRadius,
          onRadiusChanged: (newRadius) {
            setState(() => _currentRadius = newRadius);
            // Recargar búsqueda con nuevo radio
            _searchStores(newRadius);
          },
        ),
      ),
  ],
)
```

### Paso 3: Usar el radio en búsquedas

```dart
void _searchStores(double radius) {
  _geoService.searchNearbyStores(
    latitude: userLat,
    longitude: userLng,
    radiusInKm: radius, // Usa el radio seleccionado
  ).listen((stores) {
    setState(() => _nearbyStores = stores);
  });
}
```

## Flujo de Usuario

1. Usuario abre el mapa → Se carga con radio de **1 km** (guardado o default)
2. Ve tiendas muy cercanas inicialmente
3. Puede hacer tap en el botón compacto "1.0 km"
4. Se expande el panel con slider y opciones
5. Selecciona un nuevo radio (ej: 5 km)
6. Se guarda automáticamente la preferencia
7. El mapa se actualiza con tiendas en el nuevo radio
8. La próxima vez que abra la app, usa el último radio guardado

## Testing en Emulador

Para probar en Quito:
1. Abre el panel de controles del emulador (3 puntos)
2. Location → Ingresa: `-0.1807, -78.4678`
3. Prueba diferentes radios:
   - 1 km: Verás muy pocas tiendas (las más cercanas)
   - 5 km: Verás más opciones
   - 10 km: Verás toda la zona

## Ventajas de esta Implementación

✅ **Conservador**: Empieza con 1 km, usuarios ven lo más cercano
✅ **Flexible**: Usuario puede ajustar según necesidad
✅ **Persistente**: Guarda preferencia entre sesiones
✅ **UX clara**: Labels descriptivos en español
✅ **Performante**: Solo busca en el radio necesario
✅ **Adaptable**: Funciona para Quito, Guayaquil, etc.

## Próximos Pasos (Opcional)

- [ ] Agregar animación al mover el slider
- [ ] Mostrar número de tiendas encontradas por radio
- [ ] Sugerir aumentar radio si no hay tiendas cercanas
- [ ] Agregar "Auto" que ajuste según densidad de tiendas

