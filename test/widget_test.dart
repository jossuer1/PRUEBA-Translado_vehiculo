import 'package:autotrack/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final role in ['conductor', 'supervisor']) {
    testWidgets('Navegación de $role en móvil pequeño', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const AutoTrackApp());
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Entrar como $role'));
      if (role == 'conductor') {
        if (!tester.widget<Switch>(find.byType(Switch)).value) {
          await tap(find.byType(Switch));
        }
        await tap(find.byType(Switch));
        expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
        await tap(find.byType(Switch));
        await tap(find.text('Simular frenazo'));
      } else {
        expect(find.text('Esperando ubicación del vehículo…'), findsOneWidget);
        expect(
          tester
              .widget<OutlinedButton>(
                find.widgetWithText(OutlinedButton, 'Actualizar ruta'),
              )
              .onPressed,
          isNull,
        );
      }
      await tap(find.textContaining('Chat con'));
      await tester.pump(const Duration(seconds: 3));
      expect(
        find.text(role == 'conductor' ? 'Supervisor' : 'Conductor'),
        findsWidgets,
      );
      await tester.enterText(find.byType(TextField), 'Prueba local');
      await tap(find.byTooltip('Enviar'));
      expect(find.text('Prueba local'), findsOneWidget);
      expect(find.textContaining('No se pudo confirmar'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Prueba local',
      );
      await tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      if (role == 'conductor') expect(find.text('1'), findsOneWidget);
      await tap(find.text('Salir'));
      expect(find.text('AutoTrack'), findsOneWidget);
    });
  }
}
