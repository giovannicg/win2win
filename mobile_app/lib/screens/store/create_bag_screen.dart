import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/store_model.dart';
import '../../models/mystery_bag_model.dart';
import '../../services/mystery_bag_service.dart';
import '../../utils/validators.dart';
import '../../utils/constants.dart';

class CreateBagScreen extends StatefulWidget {
  final StoreModel store;
  final MysteryBagModel? bag;

  const CreateBagScreen({
    Key? key,
    required this.store,
    this.bag,
  }) : super(key: key);

  @override
  State<CreateBagScreen> createState() => _CreateBagScreenState();
}

class _CreateBagScreenState extends State<CreateBagScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bagService = MysteryBagService();
  final _imagePicker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _originalPriceController;
  late TextEditingController _salePriceController;

  String _selectedCategory = AppConstants.bagCategories[0];
  File? _photoFile;
  String? _existingPhotoUrl;
  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.bag != null;

    _nameController = TextEditingController(text: widget.bag?.name ?? '');
    _descriptionController = TextEditingController(text: widget.bag?.description ?? '');
    _originalPriceController = TextEditingController(
      text: widget.bag?.originalPrice.toString() ?? '',
    );
    _salePriceController = TextEditingController(
      text: widget.bag?.salePrice.toString() ?? '',
    );

    if (widget.bag != null) {
      _selectedCategory = widget.bag!.category;
      _existingPhotoUrl = widget.bag!.photoUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _originalPriceController.dispose();
    _salePriceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _photoFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final originalPrice = double.parse(_originalPriceController.text);
    final salePrice = double.parse(_salePriceController.text);

    if (salePrice >= originalPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El precio de venta debe ser menor al precio original'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    if (_isEditMode) {
      // Actualizar bolsa existente
      final success = await _bagService.updateMysteryBag(
        bagId: widget.bag!.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        originalPrice: originalPrice,
        salePrice: salePrice,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Bolsa actualizada' : 'Error al actualizar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );

        if (success) {
          Navigator.pop(context);
        }
      }
    } else {
      // Crear nueva bolsa
      final bagId = await _bagService.createMysteryBag(
        storeId: widget.store.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        originalPrice: originalPrice,
        salePrice: salePrice,
        photoFile: _photoFile,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(bagId != null ? 'Bolsa creada exitosamente' : 'Error al crear bolsa'),
            backgroundColor: bagId != null ? Colors.green : Colors.red,
          ),
        );

        if (bagId != null) {
          Navigator.pop(context);
        }
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Editar Bolsa' : 'Nueva Bolsa Sorpresa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Foto
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    image: _photoFile != null
                        ? DecorationImage(
                            image: FileImage(_photoFile!),
                            fit: BoxFit.cover,
                          )
                        : _existingPhotoUrl != null
                            ? DecorationImage(
                                image: NetworkImage(_existingPhotoUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                  ),
                  child: _photoFile == null && _existingPhotoUrl == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              'Agregar foto (opcional)',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 24),

              // Nombre
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la bolsa',
                  prefixIcon: Icon(Icons.card_giftcard),
                  hintText: 'Ej: Bolsa de Panadería',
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
                  hintText: 'Describe qué puede incluir...',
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

              // Precio original
              TextFormField(
                controller: _originalPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio original',
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: '\$ ',
                ),
                validator: Validators.validatePrice,
              ),
              const SizedBox(height: 16),

              // Precio de venta
              TextFormField(
                controller: _salePriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio de venta',
                  prefixIcon: Icon(Icons.local_offer),
                  prefixText: '\$ ',
                  hintText: 'Debe ser menor al precio original',
                ),
                validator: Validators.validatePrice,
              ),
              const SizedBox(height: 8),

              // Ahorro calculado
              if (_originalPriceController.text.isNotEmpty &&
                  _salePriceController.text.isNotEmpty)
                Builder(
                  builder: (context) {
                    final original = double.tryParse(_originalPriceController.text) ?? 0;
                    final sale = double.tryParse(_salePriceController.text) ?? 0;
                    if (original > 0 && sale > 0 && sale < original) {
                      final discount = ((original - sale) / original * 100);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '✓ Ahorro: ${discount.toStringAsFixed(0)}% (\$${(original - sale).toStringAsFixed(2)})',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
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
                    : Text(_isEditMode ? 'Guardar Cambios' : 'Crear Bolsa'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

