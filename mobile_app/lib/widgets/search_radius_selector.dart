import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../services/user_preferences_service.dart';

class SearchRadiusSelector extends StatefulWidget {
  final double currentRadius;
  final Function(double) onRadiusChanged;

  const SearchRadiusSelector({
    super.key,
    required this.currentRadius,
    required this.onRadiusChanged,
  });

  @override
  State<SearchRadiusSelector> createState() => _SearchRadiusSelectorState();
}

class _SearchRadiusSelectorState extends State<SearchRadiusSelector> {
  final UserPreferencesService _prefsService = UserPreferencesService();
  late double _selectedRadius;

  @override
  void initState() {
    super.initState();
    _selectedRadius = widget.currentRadius;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '📍 Radio de búsqueda',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                AppConstants.getSearchRadiusLabel(_selectedRadius),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Slider para ajuste fino
          Slider(
            value: _selectedRadius,
            min: AppConstants.minSearchRadius,
            max: AppConstants.maxSearchRadius,
            divisions: 19, // 0.5 km increments
            label: _getLabelForRadius(_selectedRadius),
            activeColor: Theme.of(context).primaryColor,
            onChanged: (value) {
              setState(() {
                _selectedRadius = value;
              });
            },
            onChangeEnd: (value) async {
              await _prefsService.setSearchRadius(value);
              widget.onRadiusChanged(value);
            },
          ),
          
          const SizedBox(height: 8),
          
          // Botones de acceso rápido
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.searchRadiusOptions.map((radius) {
              final isSelected = (_selectedRadius - radius).abs() < 0.1;
              
              return FilterChip(
                label: Text(
                  _getLabelForRadius(radius),
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? Colors.white : Colors.grey[700],
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) async {
                  if (selected) {
                    setState(() {
                      _selectedRadius = radius;
                    });
                    await _prefsService.setSearchRadius(radius);
                    widget.onRadiusChanged(radius);
                  }
                },
                selectedColor: Theme.of(context).primaryColor,
                backgroundColor: Colors.grey[200],
                checkmarkColor: Colors.white,
              );
            }).toList(),
          ),
          
          const SizedBox(height: 8),
          
          // Información adicional
          Text(
            'Ajusta la distancia para encontrar más opciones cerca de ti',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  String _getLabelForRadius(double radius) {
    final fullLabel = AppConstants.getSearchRadiusLabel(radius);
    
    // Extraer solo la primera palabra para los chips
    if (fullLabel.contains('(')) {
      return fullLabel.split(' ')[0]; // "Muy", "Cerca", "Normal", etc.
    }
    
    // Para valores personalizados, retornar el formato corto
    if (radius < 1.0) {
      return '${(radius * 1000).toInt()} m';
    } else {
      return '${radius.toStringAsFixed(1)} km';
    }
  }
}

// Widget compacto para mostrar en el mapa
class CompactRadiusSelector extends StatelessWidget {
  final double currentRadius;
  final VoidCallback onTap;

  const CompactRadiusSelector({
    super.key,
    required this.currentRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 4,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.radar,
                size: 18,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 6),
              Text(
                _getLabel(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.expand_more,
                size: 18,
                color: Colors.grey[600],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getLabel() {
    if (currentRadius < 1.0) {
      return '${(currentRadius * 1000).toInt()} m';
    } else {
      return '${currentRadius.toStringAsFixed(1)} km';
    }
  }
}

