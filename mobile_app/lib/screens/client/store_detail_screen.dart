import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/store_model.dart';
import '../../models/mystery_bag_model.dart';
import '../../models/daily_stock_model.dart';
import '../../services/mystery_bag_service.dart';
import '../../services/daily_stock_service.dart';
import '../../services/order_service.dart';
import '../../services/auth_service.dart';
import '../../utils/date_helper.dart';

class StoreDetailScreen extends StatelessWidget {
  final StoreModel store;
  final _bagService = MysteryBagService();
  final _stockService = DailyStockService();
  final _orderService = OrderService();

  StoreDetailScreen({Key? key, required this.store}) : super(key: key);

  Future<void> _handlePurchase(
    BuildContext context,
    MysteryBagModel bag,
    DailyStockModel stock,
  ) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final userId = authService.currentUser!.uid;

    // Crear orden y reservar stock
    final orderId = await _orderService.createOrder(
      userId: userId,
      storeId: store.id,
      stockId: stock.id,
      bagId: bag.id,
      amount: bag.salePrice,
      pickupWindow: stock.pickupWindow,
    );

    if (context.mounted) {
      if (orderId != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido creado. Completa el pago en 5 minutos.'),
            backgroundColor: Colors.green,
          ),
        );
        // TODO: Navegar a pantalla de pago Payphone
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al crear pedido. Puede estar agotado.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(store.name),
              background: store.photos.isNotEmpty
                  ? Image.network(
                      store.photos.first,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: const Color(0xFF00A651),
                      child: const Icon(
                        Icons.store,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Información de la tienda
                  Text(
                    store.description,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.category, size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(store.category),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(child: Text(store.address)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        'Retiro: ${DateHelper.getPickupWindowLabel(store.pickupWindow)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Ofertas Disponibles Hoy',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          StreamBuilder<List<DailyStockModel>>(
            stream: _stockService.streamAvailableStockToday(store.id),
            builder: (context, stockSnapshot) {
              if (stockSnapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final stockList = stockSnapshot.data ?? [];

              if (stockList.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No hay ofertas disponibles hoy',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Vuelve mañana para ver nuevas ofertas',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final stock = stockList[index];
                    return FutureBuilder<MysteryBagModel?>(
                      future: _bagService.getMysteryBagById(stock.bagId),
                      builder: (context, bagSnapshot) {
                        if (!bagSnapshot.hasData) {
                          return const SizedBox.shrink();
                        }

                        final bag = bagSnapshot.data!;

                        return _BagOfferCard(
                          bag: bag,
                          stock: stock,
                          onPurchase: () => _handlePurchase(context, bag, stock),
                        );
                      },
                    );
                  },
                  childCount: stockList.length,
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }
}

class _BagOfferCard extends StatelessWidget {
  final MysteryBagModel bag;
  final DailyStockModel stock;
  final VoidCallback onPurchase;

  const _BagOfferCard({
    required this.bag,
    required this.stock,
    required this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Foto
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
                image: bag.photoUrl != null
                    ? DecorationImage(
                        image: NetworkImage(bag.photoUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: bag.photoUrl == null
                  ? const Icon(Icons.card_giftcard, size: 40, color: Colors.grey)
                  : null,
            ),
            const SizedBox(width: 16),
            
            // Información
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
                  const SizedBox(height: 4),
                  Text(
                    bag.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        DateHelper.formatCurrency(bag.originalPrice),
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateHelper.formatCurrency(bag.salePrice),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00A651),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-${bag.discountPercentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.inventory_2, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${stock.availableQuantity} disponibles',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onPurchase,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text('Comprar Ahora'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

