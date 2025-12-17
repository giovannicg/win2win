import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:win2win/widgets/search_radius_selector.dart';
import 'package:win2win/utils/constants.dart';

void main() {
  group('SearchRadiusSelector', () {
    testWidgets('muestra el radio actual correctamente', (WidgetTester tester) async {
      double currentRadius = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchRadiusSelector(
              currentRadius: currentRadius,
              onRadiusChanged: (newRadius) {},
            ),
          ),
        ),
      );

      // Debe mostrar el label del radio actual
      expect(find.text('Cerca (1 km)'), findsOneWidget);
      expect(find.text('📍 Radio de búsqueda'), findsOneWidget);
    });

    testWidgets('muestra todas las opciones predefinidas', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchRadiusSelector(
              currentRadius: 1.0,
              onRadiusChanged: (newRadius) {},
            ),
          ),
        ),
      );

      // Debe mostrar todos los FilterChips
      expect(
        find.byType(FilterChip),
        findsNWidgets(AppConstants.searchRadiusOptions.length),
      );
    });

    testWidgets('muestra el slider correctamente', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchRadiusSelector(
              currentRadius: 1.0,
              onRadiusChanged: (newRadius) {},
            ),
          ),
        ),
      );

      // Debe tener un slider
      final slider = find.byType(Slider);
      expect(slider, findsOneWidget);

      // El slider debe estar en el valor correcto
      final sliderWidget = tester.widget<Slider>(slider);
      expect(sliderWidget.value, equals(1.0));
    });

    testWidgets('marca el chip correcto como seleccionado', (WidgetTester tester) async {
      const testRadius = 2.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchRadiusSelector(
              currentRadius: testRadius,
              onRadiusChanged: (newRadius) {},
            ),
          ),
        ),
      );

      // Buscar todos los FilterChips
      final chips = find.byType(FilterChip);

      // Verificar que solo uno está seleccionado
      int selectedCount = 0;
      for (int i = 0; i < AppConstants.searchRadiusOptions.length; i++) {
        final chip = tester.widget<FilterChip>(chips.at(i));
        if (chip.selected) selectedCount++;
      }

      expect(selectedCount, equals(1));
    });
  });

  group('CompactRadiusSelector', () {
    testWidgets('muestra el radio actual en formato compacto', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompactRadiusSelector(
              currentRadius: 1.0,
              onTap: () {},
            ),
          ),
        ),
      );

      // Debe mostrar "1.0 km"
      expect(find.textContaining('1.0 km'), findsOneWidget);
    });

    testWidgets('muestra radio en metros cuando es menor a 1 km', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompactRadiusSelector(
              currentRadius: 0.5,
              onTap: () {},
            ),
          ),
        ),
      );

      // Debe mostrar "500 m"
      expect(find.textContaining('500 m'), findsOneWidget);
    });

    testWidgets('llama onTap cuando se presiona', (WidgetTester tester) async {
      bool wasTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompactRadiusSelector(
              currentRadius: 1.0,
              onTap: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      );

      // Tap en el widget
      await tester.tap(find.byType(CompactRadiusSelector));
      await tester.pump();

      expect(wasTapped, isTrue);
    });

    testWidgets('muestra el ícono de radar', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompactRadiusSelector(
              currentRadius: 1.0,
              onTap: () {},
            ),
          ),
        ),
      );

      // Debe mostrar el ícono
      expect(find.byIcon(Icons.radar), findsOneWidget);
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
    });
  });
}

