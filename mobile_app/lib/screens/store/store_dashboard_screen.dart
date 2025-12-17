import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/store_model.dart';
import '../../models/mystery_bag_model.dart';
import '../../models/daily_stock_model.dart';
import '../../services/store_service.dart';
import '../../services/mystery_bag_service.dart';
import '../../services/daily_stock_service.dart';
import 'create_store_screen.dart';
import 'create_bag_screen.dart';
import 'manage_daily_stock_screen.dart';
import 'store_diagnostics_screen.dart';

class StoreDashboardScreen extends StatefulWidget {
  const StoreDashboardScreen({super.key});

  @override
  State<StoreDashboardScreen> createState() => _StoreDashboardScreenState();
}

class _StoreDashboardScreenState extends State<StoreDashboardScreen> {
  final StoreService _storeService = StoreService();
  final MysteryBagService _bagService = MysteryBagService();
  final DailyStockService _stockService = DailyStockService();

  StoreModel? _myStore;
  List<MysteryBagModel> _myBags = [];
  Map<String, DailyStockModel?> _todayStocks = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStoreData();
  }

  Future<void> _loadStoreData() async {
    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Cargar tienda del usuario
      final store = await _storeService.getStoreByOwnerId(userId);

      if (store != null) {
        // Cargar bolsas de la tienda
        final bags = await _bagService.getBagsByStore(store.id);

        // Cargar stock de hoy para cada bolsa
        Map<String, DailyStockModel?> stocks = {};
        for (var bag in bags) {
          final stock = await _stockService.getTodayStock(bag.id);
          stocks[bag.id] = stock;
        }

        setState(() {
          _myStore = store;
          _myBags = bags;
          _todayStocks = stocks;
        });
      }
    } catch (e) {
      print('Error loading store data: $e');
      _showErrorSnackBar('Error al cargar datos de la tienda');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Si no tiene tienda, mostrar pantalla de crear tienda
    if (_myStore == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('🏪 Mi Restaurante'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.store_outlined,
                  size: 100,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Aún no tienes un restaurante registrado',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Crea tu perfil de restaurante y empieza a vender tus bolsas sorpresa',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreateStoreScreen(),
                      ),
                    );
                    if (result == true) {
                      _loadStoreData();
                    }
                  },
                  icon: const Icon(Icons.add_business),
                  label: const Text('Crear Mi Restaurante'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Dashboard principal
    return Scaffold(
      appBar: AppBar(
        title: Text(_myStore!.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Diagnóstico',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StoreDiagnosticsScreen(storeId: _myStore!.id),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Ir a configuración de tienda
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStoreData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Estado de la tienda
              _buildStoreStatus(),
              
              const SizedBox(height: 24),
              
              // Estadísticas rápidas
              _buildQuickStats(),
              
              const SizedBox(height: 24),
              
              // Bolsas sorpresa
              _buildBagsSection(),
              
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateBagScreen(storeId: _myStore!.id),
            ),
          );
          if (result == true) {
            _loadStoreData();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva Bolsa'),
      ),
    );
  }

  Widget _buildStoreStatus() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: _myStore!.verified
                      ? Colors.green
                      : Colors.orange,
                  child: Icon(
                    _myStore!.verified ? Icons.verified : Icons.pending,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _myStore!.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _myStore!.address,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _myStore!.active,
                  onChanged: (value) async {
                    final success = await _storeService.toggleStoreActive(
                      _myStore!.id,
                      value,
                    );
                    if (success) {
                      setState(() {
                        _myStore = _myStore!.copyWith(active: value);
                      });
                      _showSuccessSnackBar(
                        value
                            ? 'Tienda activada'
                            : 'Tienda desactivada',
                      );
                    }
                  },
                ),
              ],
            ),
            if (!_myStore!.verified) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tu tienda está pendiente de verificación',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final todayStocksActive = _todayStocks.values
        .where((s) => s != null && s.active && s.availableQuantity > 0)
        .length;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.inventory_2,
            label: 'Bolsas',
            value: '${_myBags.length}',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.shopping_bag,
            label: 'Disponibles Hoy',
            value: '$todayStocksActive',
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildBagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mis Bolsas Sorpresa',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        if (_myBags.isEmpty)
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
                    'Aún no tienes bolsas sorpresa',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _myBags.length,
            itemBuilder: (context, index) {
              final bag = _myBags[index];
              final todayStock = _todayStocks[bag.id];

              return _BagCard(
                bag: bag,
                todayStock: todayStock,
                onManageStock: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManageDailyStockScreen(
                        bag: bag,
                        currentStock: todayStock,
                      ),
                    ),
                  );
                  if (result == true) {
                    _loadStoreData();
                  }
                },
              );
            },
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BagCard extends StatelessWidget {
  final MysteryBagModel bag;
  final DailyStockModel? todayStock;
  final VoidCallback onManageStock;

  const _BagCard({
    required this.bag,
    required this.todayStock,
    required this.onManageStock,
  });

  @override
  Widget build(BuildContext context) {
    final hasStock = todayStock != null && 
        todayStock!.active && 
        todayStock!.availableQuantity > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.inventory_2,
                    color: Colors.orange[700],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bag.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        bag.category,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: hasStock ? Colors.green[50] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hasStock
                        ? '${todayStock!.availableQuantity} disponibles'
                        : 'Sin stock',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: hasStock ? Colors.green[700] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Precio de venta',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '\$${bag.salePrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: onManageStock,
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(hasStock ? 'Ajustar Stock' : 'Activar Hoy'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

