import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';

/// Pantalla temporal para verificar información del usuario
/// SOLO PARA DESARROLLO - Eliminar en producción
class DebugUserInfoScreen extends StatelessWidget {
  const DebugUserInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug - Info de Usuario'),
      ),
      body: user == null
          ? const Center(child: Text('No hay usuario autenticado'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoCard(
                    title: 'Información Básica',
                    items: {
                      'UID': user.uid,
                      'Nombre': user.name,
                      'Email': user.email,
                      'Teléfono': user.phone,
                      'Activo': user.active ? 'Sí' : 'No',
                    },
                  ),
                  const SizedBox(height: 16),
                  _InfoCard(
                    title: 'ROL ACTUAL',
                    items: {
                      'Rol en Firestore': user.role,
                      'Es Cliente': user.isClient ? 'SÍ ✅' : 'NO ❌',
                      'Es Restaurante': user.isStore ? 'SÍ ✅' : 'NO ❌',
                      'Es Admin': user.isAdmin ? 'SÍ ✅' : 'NO ❌',
                    },
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '⚠️ NOTA IMPORTANTE',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Si tu rol actual es "client" pero quieres acceder al dashboard de restaurante:\n\n'
                            '1. Ve a Firebase Console\n'
                            '2. Firestore Database → users\n'
                            '3. Busca tu usuario por email\n'
                            '4. Cambia el campo "role" de "client" a "store"\n'
                            '5. Cierra sesión y vuelve a entrar\n\n'
                            'O crea una nueva cuenta seleccionando "Restaurante" al registrarte.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await authService.signOut();
                        if (context.mounted) {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Cerrar Sesión'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Map<String, String> items;
  final Color? color;

  const _InfoCard({
    required this.title,
    required this.items,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color?.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color ?? Colors.black,
              ),
            ),
            const Divider(height: 24),
            ...items.entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          '${entry.key}:',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}


