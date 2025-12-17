import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/store_model.dart';
import '../../services/geolocation_service.dart';
import '../../services/user_preferences_service.dart';
import '../../widgets/search_radius_selector.dart';
import '../../utils/constants.dart';
import 'store_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final GeolocationService _geoService = GeolocationService();
  final UserPreferencesService _prefsService = UserPreferencesService();

  GoogleMapController? _mapController;
  Position? _currentPosition;
  List<StoreModel> _nearbyStores = [];
  Set<Marker> _markers = {};
  bool _isLoading = true;
  bool _showRadiusSelector = false;
  double _currentRadius = AppConstants.defaultSearchRadius;
  Circle? _searchRadiusCircle;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    setState(() => _isLoading = true);

    try {
      // Cargar radio guardado
      _currentRadius = await _prefsService.getSearchRadius();

      // Intentar obtener última ubicación conocida primero (rápido)
      final lastLocation = await _geoService.getLastKnownLocation();
      if (lastLocation != null) {
        setState(() {
          _currentPosition = lastLocation;
        });
        _searchNearbyStores();
      }

      // Luego obtener ubicación actual (más preciso)
      final currentLocation = await _geoService.getCurrentLocation();
      if (currentLocation != null) {
        setState(() {
          _currentPosition = currentLocation;
        });
        _searchNearbyStores();
      } else {
        // Si no hay permisos, usar ubicación por defecto (Quito)
        _showLocationPermissionDialog();
        setState(() {
          _currentPosition = Position(
            latitude: AppConstants.defaultLatitude,
            longitude: AppConstants.defaultLongitude,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          );
        });
      }
    } catch (e) {
      print('Error initializing map: $e');
      _showErrorSnackBar('Error al obtener ubicación');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _searchNearbyStores() {
    if (_currentPosition == null) {
      print('⚠️ No hay ubicación actual para buscar tiendas');
      return;
    }

    print('🗺️ Iniciando búsqueda de tiendas...');
    print('📍 Ubicación usuario: (${_currentPosition!.latitude}, ${_currentPosition!.longitude})');
    print('📏 Radio: $_currentRadius km');

    _geoService
        .searchNearbyStoresWithStock(
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      radiusInKm: _currentRadius,
    )
        .listen(
      (stores) {
        print('📊 Resultado de búsqueda: ${stores.length} tiendas encontradas');
        setState(() {
          _nearbyStores = stores;
          _updateMarkers();
          _updateSearchCircle();
        });
        
        if (stores.isEmpty) {
          print('⚠️ No se encontraron tiendas. Verifica:');
          print('   1. Que la tienda esté activa y verificada');
          print('   2. Que tenga stock disponible para hoy');
          print('   3. Que esté dentro del radio de búsqueda');
        }
      },
      onError: (error) {
        print('❌ Error searching stores: $error');
        _showErrorSnackBar('Error al buscar tiendas: $error');
      },
    );
  }

  void _updateMarkers() {
    _markers.clear();

    // Marcador de ubicación del usuario
    if (_currentPosition != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Tu ubicación'),
        ),
      );
    }

    // Marcadores de tiendas
    for (var store in _nearbyStores) {
      _markers.add(
        Marker(
          markerId: MarkerId(store.id),
          position: LatLng(
            store.location.latitude,
            store.location.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: InfoWindow(
            title: store.name,
            snippet: store.address,
            onTap: () => _navigateToStoreDetail(store),
          ),
          onTap: () => _navigateToStoreDetail(store),
        ),
      );
    }
  }

  void _updateSearchCircle() {
    if (_currentPosition == null) return;

    _searchRadiusCircle = Circle(
      circleId: const CircleId('search_radius'),
      center: LatLng(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      ),
      radius: _currentRadius * 1000, // convertir km a metros
      fillColor: Colors.green.withOpacity(0.08),
      strokeColor: Colors.green.withOpacity(0.4),
      strokeWidth: 2,
    );
  }

  void _handleRadiusChanged(double newRadius) {
    setState(() {
      _currentRadius = newRadius;
      _showRadiusSelector = false; // Cerrar selector
    });

    _searchNearbyStores();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Buscando tiendas en ${_formatRadius(newRadius)}'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _centerOnUserLocation() async {
    if (_currentPosition == null) {
      final position = await _geoService.getCurrentLocation();
      if (position != null) {
        setState(() => _currentPosition = position);
        _searchNearbyStores();
      }
    }

    if (_currentPosition != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          14.0,
        ),
      );
    }
  }

  void _navigateToStoreDetail(StoreModel store) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoreDetailScreen(store: store),
      ),
    );
  }

  void _showLocationPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permiso de ubicación'),
        content: const Text(
          'Para encontrar tiendas cercanas, necesitamos acceso a tu ubicación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _geoService.openLocationSettings();
            },
            child: const Text('Abrir configuración'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatRadius(double radius) {
    if (radius < 1.0) {
      return '${(radius * 1000).toInt()} metros';
    } else {
      return '${radius.toStringAsFixed(1)} km';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🗺️ Tiendas Cercanas'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _searchNearbyStores,
            tooltip: 'Actualizar búsqueda',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Obteniendo tu ubicación...'),
                ],
              ),
            )
          : Stack(
              children: [
                // Mapa
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(
                      _currentPosition?.latitude ?? AppConstants.defaultLatitude,
                      _currentPosition?.longitude ??
                          AppConstants.defaultLongitude,
                    ),
                    zoom: 14.0,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  markers: _markers,
                  circles: _searchRadiusCircle != null
                      ? {_searchRadiusCircle!}
                      : {},
                  myLocationEnabled: false, // Usamos nuestro propio marcador
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                ),

                // Selector de radio compacto (parte superior)
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: CompactRadiusSelector(
                    currentRadius: _currentRadius,
                    onTap: () {
                      setState(() {
                        _showRadiusSelector = !_showRadiusSelector;
                      });
                    },
                  ),
                ),

                // Panel expandible del selector
                if (_showRadiusSelector)
                  Positioned(
                    top: 60,
                    left: 16,
                    right: 16,
                    child: SearchRadiusSelector(
                      currentRadius: _currentRadius,
                      onRadiusChanged: _handleRadiusChanged,
                    ),
                  ),

                // Contador de tiendas encontradas
                Positioned(
                  top: _showRadiusSelector ? 350 : 60,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.store,
                          size: 16,
                          color: _nearbyStores.isEmpty
                              ? Colors.grey
                              : Colors.green,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_nearbyStores.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Botón de centrar en ubicación
                Positioned(
                  bottom: 100,
                  right: 16,
                  child: FloatingActionButton(
                    heroTag: 'center_location',
                    onPressed: _centerOnUserLocation,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.my_location,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),

                // Lista de tiendas en la parte inferior
                if (_nearbyStores.isNotEmpty)
                  DraggableScrollableSheet(
                    initialChildSize: 0.15,
                    minChildSize: 0.15,
                    maxChildSize: 0.6,
                    builder: (context, scrollController) {
                      return Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, -2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Handle para arrastrar
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_nearbyStores.length} tienda${_nearbyStores.length != 1 ? 's' : ''} cerca',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'con stock disponible',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            Expanded(
                              child: ListView.builder(
                                controller: scrollController,
                                itemCount: _nearbyStores.length,
                                itemBuilder: (context, index) {
                                  final store = _nearbyStores[index];
                                  final distance = _geoService.calculateDistance(
                                    lat1: _currentPosition!.latitude,
                                    lon1: _currentPosition!.longitude,
                                    lat2: store.location.latitude,
                                    lon2: store.location.longitude,
                                  );

                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor:
                                          Theme.of(context).primaryColor,
                                      child: const Icon(
                                        Icons.store,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    title: Text(
                                      store.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${distance.toStringAsFixed(1)} km • ${store.address}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                    ),
                                    onTap: () => _navigateToStoreDetail(store),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                // Mensaje cuando no hay tiendas
                if (_nearbyStores.isEmpty && !_isLoading)
                  Positioned(
                    bottom: 100,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'No hay tiendas disponibles',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Intenta aumentar el radio de búsqueda',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
