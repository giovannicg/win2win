import 'package:flutter/material.dart';
import '../../models/mystery_bag_model.dart';
import '../../models/daily_stock_model.dart';
import '../../services/daily_stock_service.dart';

class ManageDailyStockScreen extends StatefulWidget {
  final MysteryBagModel bag;
  final DailyStockModel? currentStock;

  const ManageDailyStockScreen({
    super.key,
    required this.bag,
    this.currentStock,
  });

  @override
  State<ManageDailyStockScreen> createState() => _ManageDailyStockScreenState();
}

class _ManageDailyStockScreenState extends State<ManageDailyStockScreen> {
  final DailyStockService _stockService = DailyStockService();
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _quantityController;
  late String _pickupWindow;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: widget.currentStock?.totalQuantity.toString() ?? '10',
    );
    _pickupWindow = widget.currentStock?.pickupWindow ?? '18:00-20:00';
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _saveStock() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final quantity = int.parse(_quantityController.text);

      final success = await _stockService.setDailyStock(
        bagId: widget.bag.id,
        storeId: widget.bag.storeId,
        quantity: quantity,
        pickupWindow: _pickupWindow,
      );

      if (mounted) {
        if (success != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Stock actualizado correctamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Error al actualizar stock'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deactivateStock() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desactivar stock'),
        content: const Text(
          '¿Estás seguro de que quieres desactivar el stock de hoy?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Desactivar'),
          ),
        ],
      ),
    );

    if (confirm != true || widget.currentStock == null) return;

    setState(() => _isLoading = true);

    try {
      final success = await _stockService.deactivateStock(
        widget.currentStock!.id,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Stock desactivado'),
              backgroundColor: Colors.orange,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al desactivar stock'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Stock Diario'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info de la bolsa
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.bag.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.bag.category,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Precio: \$${widget.bag.salePrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Fecha
              Text(
                'Stock para HOY: ${_formatDate(DateTime.now())}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              // Cantidad
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cantidad disponible',
                  hintText: 'Ej: 10',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                  helperText: 'Cantidad de bolsas que tendrás disponibles hoy',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa una cantidad';
                  }
                  final number = int.tryParse(value);
                  if (number == null || number <= 0) {
                    return 'Ingresa un número válido mayor a 0';
                  }
                  if (number > 50) {
                    return 'Máximo 50 unidades por día';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Horario de retiro
              DropdownButtonFormField<String>(
                value: _pickupWindow,
                decoration: const InputDecoration(
                  labelText: 'Horario de retiro',
                  prefixIcon: Icon(Icons.access_time),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: '17:00-19:00',
                    child: Text('17:00 - 19:00'),
                  ),
                  DropdownMenuItem(
                    value: '18:00-20:00',
                    child: Text('18:00 - 20:00'),
                  ),
                  DropdownMenuItem(
                    value: '19:00-21:00',
                    child: Text('19:00 - 21:00'),
                  ),
                  DropdownMenuItem(
                    value: '20:00-22:00',
                    child: Text('20:00 - 22:00'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _pickupWindow = value);
                  }
                },
              ),

              const SizedBox(height: 24),

              // Info adicional
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'El stock que actives será visible para los clientes inmediatamente',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Botón guardar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveStock,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _isLoading
                        ? 'Guardando...'
                        : widget.currentStock == null
                            ? 'Activar Stock'
                            : 'Actualizar Stock',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),

              // Botón desactivar (solo si ya existe stock)
              if (widget.currentStock != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _deactivateStock,
                    icon: const Icon(Icons.block),
                    label: const Text('Desactivar Stock de Hoy'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre'
    ];
    
    return '${date.day} de ${months[date.month - 1]} de ${date.year}';
  }
}

