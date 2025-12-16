class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa un correo electrónico';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Por favor ingresa un correo válido';
    }
    
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa una contraseña';
    }
    
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa un nombre';
    }
    
    if (value.length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }
    
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa un teléfono';
    }
    
    // Formato ecuatoriano: 09XXXXXXXX o +593 9XXXXXXXX
    final phoneRegex = RegExp(r'^(\+593|0)?[9][0-9]{8}$');
    
    if (!phoneRegex.hasMatch(value.replaceAll(' ', '').replaceAll('-', ''))) {
      return 'Por favor ingresa un teléfono válido (ej: 0998765432)';
    }
    
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa un precio';
    }
    
    final price = double.tryParse(value);
    
    if (price == null || price <= 0) {
      return 'Por favor ingresa un precio válido';
    }
    
    if (price > 1000) {
      return 'El precio no puede ser mayor a \$1000';
    }
    
    return null;
  }

  static String? validateQuantity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa una cantidad';
    }
    
    final quantity = int.tryParse(value);
    
    if (quantity == null || quantity <= 0) {
      return 'Por favor ingresa una cantidad válida';
    }
    
    if (quantity > 50) {
      return 'La cantidad no puede ser mayor a 50';
    }
    
    return null;
  }

  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa una dirección';
    }
    
    if (value.length < 10) {
      return 'La dirección debe ser más específica';
    }
    
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa $fieldName';
    }
    return null;
  }
}

