import 'dart:async';
import 'dart:convert';

import 'package:autotrack/controllers/route_controller.dart';
import 'package:autotrack/models/location_record.dart';
import 'package:autotrack/services/route_service.dart';
import 'package:autotrack/widgets/route_summary.dart';
import 'package:autotrack/widgets/vehicle_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

const origin = LocationRecord(latitud: -0.22, longitud: -78.51);
const next = LocationRecord(latitud: -0.21, longitud: -78.4);
http.Response valid({
  num seconds = 7478.6,
  num distance = 62131.5,
  num lat = -0.22,
}) => http.Response(
  jsonEncode({
    'code': 'Ok',
    'routes': [
      {
        'distance': distance,
        'duration': seconds,
        'geometry': {
          'type': 'LineString',
          'coordinates': [
            [-78.51, lat],
            [-78.191, -0.2105],
          ],
        },
      },
    ],
  }),
  200,
);

void main() {
  test(
    'Envía longitud primero, interpreta GeoJSON y convierte unidades',
    () async {
      final service = RouteService(
        client: MockClient((request) async {
          expect(request.url.host, 'router.project-osrm.org');
          expect(
            request.url.path,
            '/route/v1/driving/-78.51,-0.22;-78.191,-0.2105',
          );
          expect(request.url.queryParameters, {
            'overview': 'full',
            'geometries': 'geojson',
          });
          return valid();
        }),
      );
      addTearDown(service.dispose);
      final route = await service.fetch(origin);
      expect(route.distanceLabel, '62,13 km');
      expect(route.durationLabel, '2 h 5 min');
      expect(route.points.first, const LatLng(-0.22, -78.51));
    },
  );
  test('Convierte trayectos de menos de una hora', () async {
    final service = RouteService(
      client: MockClient((_) async => valid(seconds: 605)),
    );
    addTearDown(service.dispose);
    expect((await service.fetch(origin)).durationLabel, '11 min');
  });
  test(
    'Rechaza errores HTTP y OSRM, rutas vacías, medidas y puntos inválidos',
    () async {
      for (final response in [
        http.Response('Error', 503),
        http.Response('{"code":"NoRoute"}', 200),
        http.Response('{"code":"Ok","routes":[]}', 200),
        http.Response('no json', 200),
        valid(distance: -1),
        valid(lat: 95),
      ]) {
        final service = RouteService(client: MockClient((_) async => response));
        await expectLater(service.fetch(origin), throwsA(anything));
        service.dispose();
      }
    },
  );
  test('Controla el tiempo máximo de espera', () async {
    final service = RouteService(
      timeout: const Duration(milliseconds: 5),
      client: MockClient((_) => Completer<http.Response>().future),
    );
    addTearDown(service.dispose);
    await expectLater(service.fetch(origin), throwsA(isA<TimeoutException>()));
  });
  testWidgets(
    'Una consulta inicial, movimiento sin recálculo y actualización manual',
    (tester) async {
      final position = ValueNotifier<LocationRecord?>(null);
      final calls = <Uri>[];
      final pending = Completer<http.Response>();
      final controller = RouteController(
        position,
        service: RouteService(
          client: MockClient((request) async {
            calls.add(request.url);
            return calls.length == 1 ? pending.future : valid(seconds: 120);
          }),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                VehicleMap(
                  position: position,
                  route: controller,
                  tiles: const SizedBox.shrink(),
                ),
                RouteSummary(controller: controller),
              ],
            ),
          ),
        ),
      );
      expect(calls, isEmpty);
      position.value = origin;
      await tester.pump();
      expect(controller.loading, isTrue);
      await controller.refresh();
      pending.complete(valid());
      await tester.pumpAndSettle();
      expect(find.byType(PolylineLayer), findsOneWidget);
      expect(find.text('62,13 km'), findsOneWidget);
      expect(controller.lastQuery, isNotNull);
      position.value = next;
      await tester.pumpAndSettle();
      expect(calls.length, 1);
      await tester.tap(find.text('Actualizar ruta'));
      await tester.pumpAndSettle();
      expect(calls.last.path, contains('-78.4,-0.21;'));
      expect(find.text('2 min'), findsOneWidget);
      expect(calls.length, 2);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      position.dispose();
    },
  );
  testWidgets('Fallo de conexión y recuperación al reintentar', (tester) async {
    final position = ValueNotifier<LocationRecord?>(origin);
    bool offline = true;
    final controller = RouteController(
      position,
      service: RouteService(
        client: MockClient((_) async {
          if (offline) throw http.ClientException('Sin red');
          return valid();
        }),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RouteSummary(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.failed, isTrue);
    expect(controller.result, isNull);
    expect(
      find.text('No se puede calcular el tiempo de llegada'),
      findsOneWidget,
    );
    offline = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(controller.loading, isFalse);
    expect(controller.failed, isFalse);
    expect(controller.result, isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    position.dispose();
  });
}
