import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/store_model.dart';
import '../../models/mystery_bag_model.dart';
import '../../models/daily_stock_model.dart';
import '../../services/mystery_bag_service.dart';
import '../../services/daily_stock_service.dart';
import '../../services/geolocation_service.dart';
import '../../utils/constants.dart';

class StoreDetailScreen extends StatefulWidget {
  final StoreModel store;

  const StoreDetailScreen({
    super.key,
    required this.store,
  });

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  final MysteryBagService _bagService = MysteryBagService();
  final DailyStockService _stockService = DailyStockService();
  final GeolocationService _geoService = GeolocationService();

  List<MysteryBagModel> _availableBags = [];
  Map<String, DailyStockModel> _stockMap = {};
  bool _isLoading = true;
  double? _distanceKm;

  @override
  void initState() {
    super.initState();
    _loadStoreData();
  }

  Future<void> _loadStoreData() async {
    setState(() => _isLoading = true);

    try {
      // Cargar bolsas de la tienda
      final bags = await _bagService.getBagsByStore(widget.store.id);

      // Cargar stock disponible hoy para cada bolsa
      Map<String, DailyStockModel> stockMap = {};
      for (var bag in bags) {
        final stock = await _stockService.getTodayStock(bag.id);
        if (stock != null && stock.active && stock.availableQuantity > 0) {
          stockMap[bag.id] = stock;
        }
      }

      // Calcular distancia si tenemos ubicación del usuario
      final userPosition = await _geoService.getCurrentLocation();
      double? distance;
      if (userPosition != null) {
        distance = _geoService.calculateDistance(
          lat1: userPosition.latitude,
          lon1: userPosition.longitude,
          lat2: widget.store.location.latitude,
          lon2: widget.store.location.longitude,
        );
      }

      setState(() {
        _availableBags = bags.where((bag) => stockMap.containsKey(bag.id)).toList();
        _stockMap = stockMap;
        _distanceKm = distance;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading store data: $e');
      setState(() => _isLoading = false);
      _showErrorSnackBar('Error al cargar información de la tienda');
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                // App Bar con imagen
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.store.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    background: widget.store.photos.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: widget.store.photos.first,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.store, size: 80),
                            ),
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.store, size: 80),
                          ),
                  ),
                ),

                // Información de la tienda
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dirección y distancia
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.store.address,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            if (_distanceKm != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${_distanceKm!.toStringAsFixed(1)} km',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Horario de retiro
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Horario de retiro: ${widget.store.schedule['pickup'] ?? 'Por confirmar'}',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Teléfono
                        if (widget.store.phone.isNotEmpty)
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                widget.store.phone,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),

                        const SizedBox(height: 24),

                        // Título de bolsas disponibles
                        Text(
                          'Bolsas disponibles hoy (${_availableBags.length})',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        if (_availableBags.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.inventory_2_outlined,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No hay bolsas disponibles hoy',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Lista de bolsas disponibles
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final bag = _availableBags[index];
                      final stock = _stockMap[bag.id]!;

                      return _BagCard(
                        bag: bag,
                        stock: stock,
                        store: widget.store,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BagSelectionScreen(
                                bag: bag,
                                stock: stock,
                                store: widget.store,
                              ),
                            ),
                          );
                        },
                      );
                    },
                    childCount: _availableBags.length,
                  ),
                ),

                // Espacio al final
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
              ],
            ),
    );
  }
}

class _BagCard extends StatelessWidget {
  final MysteryBagModel bag;
  final DailyStockModel stock;
  final VoidCallback onTap;

  const _BagCard({
    required this.bag,
    required this.stock,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final discount = ((1 - bag.salePrice / bag.originalPrice) * 100).round();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Ícono de categoría
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getCategoryIcon(bag.category),
                      color: Colors.orange[700],
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bag.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            bag.category,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge de descuento
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '-$discount%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                bag.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Precio original',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${AppConstants.currencySymbol}${bag.originalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Tu pagas',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${AppConstants.currencySymbol}${bag.salePrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.inventory_2,
                        size: 16,
                        color: stock.availableQuantity <= 3
                            ? Colors.orange
                            : Colors.green,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${stock.availableQuantity} disponible${stock.availableQuantity != 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: stock.availableQuantity <= 3
                              ? Colors.orange
                              : Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        stock.pickupWindow,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Panadería':
        return Icons.bakery_dining;
      case 'Restaurante':
        return Icons.restaurant;
      case 'Cafetería':
        return Icons.local_cafe;
      case 'Supermercado':
        return Icons.shopping_cart;
      case 'Comida Rápida':
        return Icons.fastfood;
      case 'Pastelería':
        return Icons.cake;
      case 'Pizzería':
        return Icons.local_pizza;
      case 'Sushi':
        return Icons.set_meal;
      case 'Comida Vegetariana':
        return Icons.eco;
      default:
        return Icons.restaurant_menu;
    }
  }
}
