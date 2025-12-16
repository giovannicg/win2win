import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/store_model.dart';
import '../../services/auth_service.dart';
import '../../services/store_service.dart';
import '../../utils/validators.dart';
import '../../utils/constants.dart';

class StoreProfileScreen extends StatefulWidget {
  final StoreModel? store;
  final Function(StoreModel) onStoreCreated;

  const StoreProfileScreen({
    Key? key,
    required this.store,
    required this.onStoreCreated,
  }) : super(key: key);

  @override
  State<StoreProfileScreen> createState() => _StoreProfileScreenState();
}

class _StoreProfileScreenState extends State<StoreProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storeService = StoreService();
  final _imagePicker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  
  String _selectedCategory = AppConstants.bagCategories[0];
  bool _isLoading = false;
  bool _isNewStore = true;

  @override
  void initState() {
    super.initState();
    _isNewStore = widget.store == null;
    
    _nameController = TextEditingController(text: widget.store?.name ?? '');
    _descriptionController = TextEditingController(text: widget.store?.description ?? '');
    _addressController = TextEditingController(text: widget.store?.address ?? '');
    _phoneController = TextEditingController(text: widget.store?.phone ?? '');
    _emailController = TextEditingController(text: widget.store?.email ?? '');
    
    if (widget.store != null) {
      _selectedCategory = widget.store!.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final authService = Provider.of<AuthService>(context, listen: false);
    final ownerId = authService.currentUser!.uid;

    if (_isNewStore) {
      // Crear nueva tienda (usando coordenadas de Quito por defecto)
      final storeId = await _storeService.createStore(
        ownerId: ownerId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        address: _addressController.text.trim(),
        latitude: AppConstants.defaultLatitude,
        longitude: AppConstants.defaultLongitude,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        category: _selectedCategory,
      );

      if (storeId != null) {
        final store = await _storeService.getStoreById(storeId);
        if (store != null) {
          widget.onStoreCreated(store);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('¡Tienda creada exitosamente!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al crear tienda'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      // Actualizar tienda existente
      final success = await _storeService.updateStore(
        storeId: widget.store!.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        category: _selectedCategory,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Perfil actualizado' : 'Error al actualizar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _handleAddPhoto() async {
    if (widget.store == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Guarda el perfil primero antes de agregar fotos'),
        ),
      );
      return;
    }

    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _isLoading = true;
      });

      final photoUrl = await _storeService.uploadStorePhoto(
        storeId: widget.store!.id,
        photoFile: File(pickedFile.path),
      );

      setState(() {
        _isLoading = false;
      });

      if (photoUrl != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto agregada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isNewStore) ...[
              const Icon(
                Icons.store,
                size: 80,
                color: Color(0xFF00A651),
              ),
              const SizedBox(height: 16),
              const Text(
                'Crea el perfil de tu tienda',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Completa los datos para comenzar a vender',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
            ] else ...[
              // Fotos de la tienda
              if (widget.store!.photos.isNotEmpty) ...[
                const Text(
                  'Fotos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.store!.photos.length + 1,
                    itemBuilder: (context, index) {
                      if (index == widget.store!.photos.length) {
                        return _buildAddPhotoCard();
                      }
                      return _buildPhotoCard(widget.store!.photos[index]);
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleAddPhoto,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Agregar Fotos'),
                ),
                const SizedBox(height: 24),
              ],
            ],

            // Nombre
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del negocio',
                prefixIcon: Icon(Icons.store),
              ),
              validator: Validators.validateName,
            ),
            const SizedBox(height: 16),

            // Descripción
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                prefixIcon: Icon(Icons.description),
                hintText: 'Describe tu negocio...',
              ),
              validator: (value) => Validators.validateRequired(value, 'descripción'),
            ),
            const SizedBox(height: 16),

            // Categoría
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                prefixIcon: Icon(Icons.category),
              ),
              items: AppConstants.bagCategories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Dirección
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Dirección',
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: Validators.validateAddress,
            ),
            const SizedBox(height: 16),

            // Teléfono
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                prefixIcon: Icon(Icons.phone),
              ),
              validator: Validators.validatePhone,
            ),
            const SizedBox(height: 16),

            // Email (opcional)
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email (opcional)',
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 32),

            // Botón guardar
            ElevatedButton(
              onPressed: _isLoading ? null : _handleSave,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(_isNewStore ? 'Crear Tienda' : 'Guardar Cambios'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard(String photoUrl) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        image: DecorationImage(
          image: NetworkImage(photoUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
              ),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Eliminar foto'),
                    content: const Text('¿Estás seguro de eliminar esta foto?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Eliminar'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && widget.store != null) {
                  await _storeService.deleteStorePhoto(
                    storeId: widget.store!.id,
                    photoUrl: photoUrl,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddPhotoCard() {
    return InkWell(
      onTap: _handleAddPhoto,
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
            SizedBox(height: 8),
            Text('Agregar', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

