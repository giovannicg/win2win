import 'package:flutter/material.dart';
import '../../models/store_model.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../utils/date_helper.dart';
import '../../utils/constants.dart';

class StoreOrdersScreen extends StatefulWidget {
  final StoreModel store;

  const StoreOrdersScreen({Key? key, required this.store}) : super(key: key);

  @override
  State<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends State<StoreOrdersScreen> {
  final _orderService = OrderService();
  bool _showOnlyActive = true;

  Future<void> _showPickupCodeDialog() async {
    final controller = TextEditingController();

    final result = await showDialog<OrderModel>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Validar Código de Retiro'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Código',
            hintText: 'ABC123',
          ),
          textCapitalization: TextCapitalization.characters,
          autofocus: true,
          onSubmitted: (_) async {
            if (controller.text.isNotEmpty) {
              final order = await _orderService.validatePickupCode(
                storeId: widget.store.id,
                pickupCode: controller.text,
              );
              if (context.mounted) {
                Navigator.pop(context, order);
              }
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final order = await _orderService.validatePickupCode(
                  storeId: widget.store.id,
                  pickupCode: controller.text,
                );
                if (context.mounted) {
                  Navigator.pop(context, order);
                }
              }
            },
            child: const Text('Buscar'),
          ),
        ],
      ),
    );

    if (result != null) {
      _confirmPickup(result);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código no válido o pedido ya retirado'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmPickup(OrderModel order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Retiro'),
        content: Text(
          'Pedido: ${order.pickupCode}\nMonto: ${DateHelper.formatCurrency(order.amount)}\n\n¿Confirmar entrega?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar Entrega'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _orderService.markAsPickedUp(order.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '¡Pedido entregado!' : 'Error al marcar como entregado'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Pedidos',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showPickupCodeDialog,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Escanear'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Activos'),
                selected: _showOnlyActive,
                onSelected: (value) {
                  setState(() {
                    _showOnlyActive = true;
                  });
                },
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Todos'),
                selected: !_showOnlyActive,
                onSelected: (value) {
                  setState(() {
                    _showOnlyActive = false;
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StreamBuilder<List<OrderModel>>(
            stream: _showOnlyActive
                ? _orderService.streamActiveStoreOrders(widget.store.id)
                : _orderService.streamStoreOrders(widget.store.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final orders = snapshot.data ?? [];

              if (orders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _showOnlyActive ? Icons.inbox_outlined : Icons.receipt_long_outlined,
                        size: 80,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _showOnlyActive
                            ? 'No hay pedidos pendientes'
                            : 'No tienes pedidos aún',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Los pedidos aparecerán aquí',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return _OrderCard(
                    order: order,
                    onMarkPickedUp: () => _confirmPickup(order),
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

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onMarkPickedUp;

  const _OrderCard({
    required this.order,
    required this.onMarkPickedUp,
  });

  Color _getStatusColor() {
    switch (order.status) {
      case AppConstants.orderStatusPaid:
        return Colors.green;
      case AppConstants.orderStatusPickedUp:
        return Colors.blue;
      case AppConstants.orderStatusCancelled:
        return Colors.red;
      case AppConstants.orderStatusReserved:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel() {
    switch (order.status) {
      case AppConstants.orderStatusPaid:
        return 'Pagado - Listo para retirar';
      case AppConstants.orderStatusPickedUp:
        return 'Entregado';
      case AppConstants.orderStatusCancelled:
        return 'Cancelado';
      case AppConstants.orderStatusReserved:
        return 'Reservado';
      case AppConstants.orderStatusExpired:
        return 'Expirado';
      default:
        return order.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _getStatusColor()),
                  ),
                  child: Text(
                    _getStatusLabel(),
                    style: TextStyle(
                      color: _getStatusColor(),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  DateHelper.formatRelative(order.createdAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Código de retiro destacado
            if (order.isPaid)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.qr_code, size: 40),
                    const SizedBox(width: 12),
                    Text(
                      order.pickupCode,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            
            // Detalles
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Monto:', style: TextStyle(color: Colors.grey)),
                Text(
                  DateHelper.formatCurrency(order.amount),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00A651),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ventana de retiro:', style: TextStyle(color: Colors.grey)),
                Text(
                  DateHelper.getPickupWindowLabel(order.pickupWindow),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            
            // Botón de acción
            if (order.isPaid) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onMarkPickedUp,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Marcar como Entregado'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

