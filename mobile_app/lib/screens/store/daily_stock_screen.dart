import 'package:flutter/material.dart';
import '../../models/store_model.dart';
import '../../models/mystery_bag_model.dart';
import '../../models/daily_stock_model.dart';
import '../../services/mystery_bag_service.dart';
import '../../services/daily_stock_service.dart';
import '../../utils/date_helper.dart';

class DailyStockScreen extends StatelessWidget {
  final StoreModel store;
  final _bagService = MysteryBagService();
  final _stockService = DailyStockService();

  DailyStockScreen({Key? key, required this.store}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.green[50],
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today, color: Color(0xFF00A651)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Stock de Hoy',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateHelper.formatDate(DateTime.now()),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Activa las bolsas que tengas disponibles hoy y define la cantidad',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<MysteryBagModel>>(
            stream: _bagService.streamActiveStoreBags(store.id),
            builder: (context, bagsSnapshot) {
              if (bagsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (bagsSnapshot.hasError) {
                return Center(child: Text('Error: ${bagsSnapshot.hasError}'));
              }

              final bags = bagsSnapshot.data ?? [];

              if (bags.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 80,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No tienes bolsas activas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'Ve a la pestaña de Bolsas y crea tus plantillas de bolsas sorpresa',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return StreamBuilder<List<DailyStockModel>>(
                stream: _stockService.streamStoreStockToday(store.id),
                builder: (context, stockSnapshot) {
                  final stockList = stockSnapshot.data ?? [];
                  final stockMap = {
                    for (var stock in stockList) stock.bagId: stock
                  };

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bags.length,
                    itemBuilder: (context, index) {
                      final bag = bags[index];
                      final stock = stockMap[bag.id];

                      return _BagStockCard(
                        bag: bag,
                        stock: stock,
                        onActivate: (quantity) async {
                          await _stockService.setDailyStock(
                            bagId: bag.id,
                            storeId: store.id,
                            quantity: quantity,
                            pickupWindow: store.pickupWindow,
                          );
                        },
                        onDeactivate: () async {
                          if (stock != null) {
                            await _stockService.deactivateDailyStock(stock.id);
                          }
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BagStockCard extends StatefulWidget {
  final MysteryBagModel bag;
  final DailyStockModel? stock;
  final Function(int) onActivate;
  final VoidCallback onDeactivate;

  const _BagStockCard({
    required this.bag,
    required this.stock,
    required this.onActivate,
    required this.onDeactivate,
  });

  @override
  State<_BagStockCard> createState() => _BagStockCardState();
}

class _BagStockCardState extends State<_BagStockCard> {
  bool get isActive => widget.stock?.active ?? false;

  Future<void> _showQuantityDialog() async {
    final controller = TextEditingController(
      text: widget.stock?.totalQuantity.toString() ?? '5',
    );

    final quantity = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cantidad Disponible'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Número de bolsas',
            hintText: 'Ej: 5',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              final qty = int.tryParse(controller.text);
              if (qty != null && qty > 0 && qty <= 50) {
                Navigator.pop(context, qty);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ingresa una cantidad válida (1-50)'),
                  ),
                );
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (quantity != null) {
      await widget.onActivate(quantity);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Foto
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
                image: widget.bag.photoUrl != null
                    ? DecorationImage(
                        image: NetworkImage(widget.bag.photoUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: widget.bag.photoUrl == null
                  ? const Icon(Icons.card_giftcard, color: Colors.grey)
                  : null,
            ),
            const SizedBox(width: 12),

            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.bag.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateHelper.formatCurrency(widget.bag.salePrice),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF00A651),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (isActive && widget.stock != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          widget.stock!.availableQuantity > 0
                              ? Icons.check_circle
                              : Icons.block,
                          size: 16,
                          color: widget.stock!.availableQuantity > 0
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.stock!.availableQuantity}/${widget.stock!.totalQuantity} disponibles',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Switch y botón
            Column(
              children: [
                Switch(
                  value: isActive,
                  onChanged: (value) async {
                    if (value) {
                      await _showQuantityDialog();
                    } else {
                      widget.onDeactivate();
                    }
                  },
                ),
                if (isActive && widget.stock != null)
                  TextButton.icon(
                    onPressed: _showQuantityDialog,
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Editar', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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

