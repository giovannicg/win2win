import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firebase_service.dart';
import '../../models/store_model.dart';

/// Pantalla para diagnosticar por qué una tienda no aparece en el mapa
class StoreDiagnosticsScreen extends StatelessWidget {
  final String storeId;

  const StoreDiagnosticsScreen({Key? key, required this.storeId})
      : super(key: key);

  Future<Map<String, dynamic>> _getDiagnostics() async {
    final today = DateTime.now();
    final todayMidnight = DateTime(today.year, today.month, today.day);
    final todayTimestamp = Timestamp.fromDate(todayMidnight);
    final todayString =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    // 1. Obtener datos de la tienda
    final storeDoc =
        await FirebaseService.storesCollection.doc(storeId).get();

    if (!storeDoc.exists) {
      return {'error': 'Tienda no encontrada'};
    }

    final store = StoreModel.fromFirestore(storeDoc);

    // 2. Obtener stock de hoy
    final stockQuery = await FirebaseService.dailyStockCollection
        .where('storeId', isEqualTo: storeId)
        .where('date', isEqualTo: todayTimestamp)
        .get();

    List<Map<String, dynamic>> stockItems = [];
    for (var doc in stockQuery.docs) {
      final data = doc.data() as Map<String, dynamic>;
      stockItems.add({
        'id': doc.id,
        'active': data['active'] ?? false,
        'availableQuantity': data['availableQuantity'] ?? 0,
        'bagName': data['bagName'] ?? 'N/A',
      });
    }

    // 3. Verificar condiciones
    bool storeActive = store.active;
    bool storeVerified = store.verified;
    bool hasGeohash = store.geohash.isNotEmpty;
    bool hasActiveStock = stockItems.any(
        (s) => s['active'] == true && (s['availableQuantity'] as int) > 0);

    bool willAppear = storeActive && storeVerified && hasActiveStock;

    return {
      'store': store,
      'storeActive': storeActive,
      'storeVerified': storeVerified,
      'hasGeohash': hasGeohash,
      'geohash': store.geohash,
      'todayDate': todayString,
      'stockItems': stockItems,
      'hasActiveStock': hasActiveStock,
      'willAppear': willAppear,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔍 Diagnóstico de Tienda'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _getDiagnostics(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No hay datos'));
          }

          final data = snapshot.data!;

          if (data.containsKey('error')) {
            return Center(child: Text(data['error']));
          }

          final willAppear = data['willAppear'] as bool;
          final storeActive = data['storeActive'] as bool;
          final storeVerified = data['storeVerified'] as bool;
          final hasActiveStock = data['hasActiveStock'] as bool;
          final stockItems = data['stockItems'] as List;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Resultado general
                Card(
                  color: willAppear
                      ? Colors.green[50]
                      : Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          willAppear ? Icons.check_circle : Icons.warning,
                          color: willAppear ? Colors.green : Colors.orange,
                          size: 48,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                willAppear
                                    ? '✅ Tu tienda APARECE en el mapa'
                                    : '⚠️ Tu tienda NO aparece en el mapa',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: willAppear ? Colors.green : Colors.orange,
                                ),
                              ),
                              if (!willAppear)
                                const Text(
                                  'Revisa los problemas abajo',
                                  style: TextStyle(fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Verificaciones de la tienda
                const Text(
                  '🏪 Estado de la Tienda',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _CheckItem(
                  label: 'Tienda activa',
                  passed: storeActive,
                  description: storeActive
                      ? 'Tu tienda está activa'
                      : 'Activa tu tienda desde el dashboard',
                ),
                _CheckItem(
                  label: 'Tienda verificada',
                  passed: storeVerified,
                  description: storeVerified
                      ? 'Tu tienda está verificada'
                      : 'Un admin debe verificar tu tienda desde Firebase',
                ),
                _CheckItem(
                  label: 'Tiene geolocalización',
                  passed: data['hasGeohash'],
                  description: data['hasGeohash']
                      ? 'Geohash: ${data['geohash']}'
                      : 'Falta configurar la ubicación',
                ),

                const SizedBox(height: 24),

                // Verificaciones del stock
                const Text(
                  '📦 Stock Disponible HOY',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Fecha: ${data['todayDate']}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 12),
                _CheckItem(
                  label: 'Tiene stock activo hoy',
                  passed: hasActiveStock,
                  description: hasActiveStock
                      ? 'Hay stock disponible para hoy'
                      : 'Necesitas activar stock desde "Gestión de Stock Diario"',
                ),

                if (stockItems.isEmpty)
                  Card(
                    color: Colors.red[50],
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.error, color: Colors.red),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No hay registros de stock para hoy.\nVe a "Gestión de Stock Diario" y activa una bolsa.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (stockItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Detalle del stock de hoy:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...stockItems.map((item) {
                    final isAvailable =
                        item['active'] == true && item['availableQuantity'] > 0;
                    return Card(
                      color: isAvailable ? Colors.green[50] : Colors.grey[100],
                      child: ListTile(
                        leading: Icon(
                          isAvailable ? Icons.check_circle : Icons.cancel,
                          color: isAvailable ? Colors.green : Colors.grey,
                        ),
                        title: Text(item['bagName']),
                        subtitle: Text(
                          'Cantidad: ${item['availableQuantity']} | ${item['active'] ? 'Activo' : 'Inactivo'}',
                        ),
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 24),

                // Soluciones
                if (!willAppear) ...[
                  const Card(
                    color: Color(0xFFFFF3E0),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lightbulb, color: Colors.orange),
                              SizedBox(width: 8),
                              Text(
                                '💡 Cómo Solucionar',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            '1. Asegúrate de que tu tienda esté activa\n'
                            '2. Pide a un admin que verifique tu tienda en Firebase Console\n'
                            '3. Ve a "Gestión de Stock Diario" en el dashboard\n'
                            '4. Activa al menos una bolsa sorpresa para HOY\n'
                            '5. Verifica que la cantidad disponible sea mayor a 0',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  final String label;
  final bool passed;
  final String description;

  const _CheckItem({
    required this.label,
    required this.passed,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          passed ? Icons.check_circle : Icons.cancel,
          color: passed ? Colors.green : Colors.red,
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
      ),
    );
  }
}

