import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/store_service.dart';
import '../../models/store_model.dart';
import '../auth/login_screen.dart';
import 'store_profile_screen.dart';
import 'mystery_bags_screen.dart';
import 'daily_stock_screen.dart';
import 'store_orders_screen.dart';

class StoreHomeScreen extends StatefulWidget {
  const StoreHomeScreen({Key? key}) : super(key: key);

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  int _selectedIndex = 0;
  final _storeService = StoreService();
  StoreModel? _store;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final ownerId = authService.currentUser?.uid;

    if (ownerId != null) {
      final store = await _storeService.getStoreByOwnerId(ownerId);
      setState(() {
        _store = store;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Widget> _getScreens() {
    if (_store == null) {
      return [
        StoreProfileScreen(
          store: null,
          onStoreCreated: (store) {
            setState(() {
              _store = store;
            });
          },
        ),
      ];
    }

    return [
      DailyStockScreen(store: _store!),
      MysteryBagsScreen(store: _store!),
      StoreOrdersScreen(store: _store!),
      StoreProfileScreen(
        store: _store,
        onStoreCreated: (store) {
          setState(() {
            _store = store;
          });
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final screens = _getScreens();

    return Scaffold(
      appBar: AppBar(
        title: Text(_store?.name ?? 'Win2Win - Restaurante'),
        actions: [
          if (_store != null)
            IconButton(
              icon: Icon(_store!.active ? Icons.toggle_on : Icons.toggle_off),
              onPressed: () async {
                await _storeService.updateStore(
                  storeId: _store!.id,
                  active: !_store!.active,
                );
                await _loadStore();
              },
              tooltip: _store!.active ? 'Desactivar tienda' : 'Activar tienda',
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: _store == null
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: 'Stock Hoy',
                ),
                NavigationDestination(
                  icon: Icon(Icons.card_giftcard_outlined),
                  selectedIcon: Icon(Icons.card_giftcard),
                  label: 'Bolsas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Pedidos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.store_outlined),
                  selectedIcon: Icon(Icons.store),
                  label: 'Perfil',
                ),
              ],
            ),
    );
  }
}

