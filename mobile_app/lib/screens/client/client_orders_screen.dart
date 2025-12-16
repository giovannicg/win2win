import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../services/auth_service.dart';
import '../../utils/date_helper.dart';
import '../../utils/constants.dart';

class ClientOrdersScreen extends StatelessWidget {
  const ClientOrdersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final userId = authService.currentUser!.uid;
    final orderService = OrderService();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.green[50],
          child: const Row(
            children: [
              Icon(Icons.receipt_long, color: Color(0xFF00A651)),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mis Pedidos',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Historial de tus compras',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<OrderModel>>(
            stream: orderService.streamUserOrders(userId),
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
                      const Icon(
                        Icons.shopping_bag_outlined,
                        size: 80,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No tienes pedidos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Explora el mapa para encontrar ofertas',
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
                  return _OrderCard(order: order);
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

  const _OrderCard({required this.order});

  Color _getStatusColor() {
    switch (order.status) {
      case AppConstants.orderStatusPaid:
        return Colors.green;
      case AppConstants.orderStatusPickedUp:
        return Colors.blue;
      case AppConstants.orderStatusCancelled:
      case AppConstants.orderStatusExpired:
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
        return 'Reservado - Completar pago';
      case AppConstants.orderStatusExpired:
        return 'Expirado';
      default:
        return order.status;
    }
  }

  IconData _getStatusIcon() {
    switch (order.status) {
      case AppConstants.orderStatusPaid:
        return Icons.check_circle;
      case AppConstants.orderStatusPickedUp:
        return Icons.done_all;
      case AppConstants.orderStatusCancelled:
      case AppConstants.orderStatusExpired:
        return Icons.cancel;
      case AppConstants.orderStatusReserved:
        return Icons.schedule;
      default:
        return Icons.info;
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
            // Estado y fecha
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      _getStatusIcon(),
                      color: _getStatusColor(),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getStatusLabel(),
                      style: TextStyle(
                        color: _getStatusColor(),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Text(
                  DateHelper.formatDate(order.createdAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Código de retiro (si está pagado)
            if (order.isPaid) ...[
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Código de Retiro',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        order.pickupCode,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Muestra este código al recoger tu pedido',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Detalles
            _DetailRow(
              label: 'Monto',
              value: DateHelper.formatCurrency(order.amount),
              valueColor: const Color(0xFF00A651),
              bold: true,
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Ventana de retiro',
              value: DateHelper.getPickupWindowLabel(order.pickupWindow),
            ),
            if (order.paidAt != null) ...[
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Pagado',
                value: DateHelper.formatDateTime(order.paidAt!),
              ),
            ],
            if (order.pickedUpAt != null) ...[
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Retirado',
                value: DateHelper.formatDateTime(order.pickedUpAt!),
              ),
            ],

            // Botón de acción (si está reservado)
            if (order.isReserved) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Navegar a pantalla de pago Payphone
                  },
                  child: const Text('Completar Pago'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: valueColor,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}

