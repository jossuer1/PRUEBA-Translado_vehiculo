import 'dart:async';

import 'package:autotrack/controllers/tracking_controller.dart';
import 'package:autotrack/controllers/supervisor_controller.dart';
import 'package:autotrack/core/config/tracking_config.dart';
import 'package:autotrack/models/location_record.dart';
import 'package:autotrack/models/braking_event.dart';
import 'package:autotrack/services/braking_recorder.dart';
import 'package:autotrack/services/braking_service.dart';
import 'package:autotrack/services/location_service.dart';
import 'package:autotrack/services/gps_service.dart';
import 'package:autotrack/widgets/vehicle_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

final point = LocationRecord(
  id: 1,
  latitud: -0.22,
  longitud: -78.2,
  fecha: DateTime.utc(2026),
);

class TestGps extends GpsService {
  bool available = true;
  int requests = 0, reads = 0;
  LocationPermission result = LocationPermission.whileInUse;
  LocationPermission current = LocationPermission.denied;
  Completer<LocationRecord>? pending;
  @override
  Future<bool> enabled() async => available;
  @override
  Future<LocationPermission> permission() async => current;
  @override
  Future<LocationPermission> request() async {
    requests++;
    return current = result;
  }

  @override
  Future<LocationRecord> read() async {
    reads++;
    return pending?.future ?? Future.value(point);
  }
}

class Store extends LocationService {
  final saved = <LocationRecord>[];
  final stream = StreamController<LocationRecord>.broadcast();
  @override
  Future<bool> save(LocationRecord location) async {
    saved.add(location);
    return true;
  }

  @override
  Future<LocationRecord?> latest() async => saved.lastOrNull;
  @override
  Stream<LocationRecord> watchLocations({void Function(bool)? onConnection}) =>
      stream.stream;
}

class Brakes extends BrakingService {
  final events = <BrakingEvent>[];
  @override
  Future<bool> register(BrakingEvent event) async {
    events.add(event);
    return true;
  }
}

class AlertStore extends BrakingService {
  final updates = StreamController<BrakingEvent>.broadcast();
  BrakingEvent alert(int id) => BrakingEvent(
    id: id,
    esPeligroso: true,
    aceleracion: -7,
    esSimulado: true,
    fecha: DateTime.utc(2026, 1, id),
  );
  @override
  Future<List<BrakingEvent>?> recentAlerts() async => [alert(2), alert(1)];
  @override
  Stream<BrakingEvent> watchAlerts({void Function(bool)? onConnection}) =>
      updates.stream;
}

void main() {
  late TestGps gps;
  late Store store;
  late TrackingController tracking;
  setUp(() {
    gps = TestGps();
    store = Store();
    tracking = TrackingController(gps: gps, storage: store);
  });
  tearDown(() async {
    tracking.dispose();
    await store.stream.close();
  });
  testWidgets(
    'Solicitud inicial, 15 segundos, pausa y reanudación sin duplicados',
    (tester) async {
      tracking.start();
      tracking.start();
      await tester.pump();
      expect(gps.requests, 1);
      expect(store.saved.single, point);
      await tester.pump(const Duration(seconds: 14));
      expect(gps.reads, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(store.saved.length, 2);
      tracking.pause();
      await tester.pump(const Duration(seconds: 30));
      expect(gps.reads, 2);
      tracking.start();
      await tester.pump();
      expect(store.saved.length, 3);
      tracking.pause();
    },
  );
  testWidgets('Denegación, bloqueo permanente, GPS desactivado y reintento', (
    tester,
  ) async {
    gps.result = LocationPermission.denied;
    tracking.start();
    await tester.pump();
    expect(tracking.problem, GpsProblem.denied);
    gps.result = LocationPermission.deniedForever;
    tracking.retry();
    await tester.pump();
    expect(tracking.problem, GpsProblem.blocked);
    gps.available = false;
    tracking.retry();
    await tester.pump();
    expect(tracking.problem, GpsProblem.disabled);
    expect(store.saved, isEmpty);
    gps.available = true;
    gps.current = LocationPermission.whileInUse;
    tracking.retry();
    await tester.pump();
    expect(store.saved.single, point);
    tracking.pause();
  });
  testWidgets('No solapa lecturas ni guarda una respuesta después de salir', (
    tester,
  ) async {
    gps.pending = Completer();
    tracking.start();
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(gps.reads, 1);
    tracking.pause();
    gps.pending!.complete(point);
    await tester.pump();
    expect(store.saved, isEmpty);
  });
  testWidgets(
    'Frenazo sin posición y con última posición válida tras error GPS',
    (tester) async {
      final brakes = Brakes();
      final recorder = BrakingRecorder(
        braking: brakes,
        location: () => tracking.latest,
      );
      const event = BrakingEvent(aceleracion: -8, esSimulado: true);
      await recorder.save(event);
      expect(brakes.events.first.latitud, isNull);
      tracking.start();
      await tester.pump();
      gps.pending = Completer();
      await tester.pump(const Duration(seconds: 15));
      gps.pending!.completeError(TimeoutException('GPS'));
      await tester.pump();
      expect(tracking.problem, GpsProblem.failure);
      await recorder.save(event);
      expect(brakes.events.last.latitud, point.latitud);
      expect(brakes.events.last.longitud, point.longitud);
      tracking.pause();
    },
  );
  testWidgets('Combina alertas previas y en vivo sin duplicar registros', (
    tester,
  ) async {
    final brakes = AlertStore();
    final supervisor = SupervisorController(locations: store, brakes: brakes)
      ..start();
    await tester.pump();
    expect(supervisor.alerts.map((a) => a.id), [2, 1]);
    brakes.updates.add(brakes.alert(2));
    brakes.updates.add(brakes.alert(3));
    await tester.pump();
    expect(supervisor.alerts.map((a) => a.id), [3, 2, 1]);
    supervisor.dispose();
    await brakes.updates.close();
  });
  testWidgets(
    'La ubicación caduca a los 45 s y se recupera sin perder el marcador',
    (tester) async {
      var now = point.fecha!;
      final supervisor = SupervisorController(
        locations: store,
        clock: () => now,
      )..start();
      await tester.pump();
      expect(supervisor.position.value, isNull);
      store.stream.add(point);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VehicleMap(
              position: supervisor.position,
              stale: supervisor.stale,
              tiles: const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final map = tester.state(find.byType(FlutterMap));
      Color? marker() => tester
          .widget<CircleAvatar>(find.byType(CircleAvatar))
          .backgroundColor;
      final blue = marker();
      now = now.add(const Duration(seconds: 44));
      await tester.pump(const Duration(seconds: 44));
      expect(supervisor.stale.value, isFalse);
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(supervisor.stale.value, isTrue);
      expect(supervisor.position.value, same(point));
      expect(marker(), Colors.grey.shade700);
      store.stream.add(
        LocationRecord(
          id: 2,
          latitud: point.latitud,
          longitud: point.longitud,
          fecha: now,
        ),
      );
      await tester.pumpAndSettle();
      expect(supervisor.stale.value, isFalse);
      expect(marker(), blue);
      expect(tester.state(find.byType(FlutterMap)), same(map));
      await tester.pumpWidget(const SizedBox.shrink());
      supervisor.dispose();
      await tester.pump(const Duration(minutes: 1));
    },
  );

  testWidgets('Una ubicación antigua del historial no se muestra como actual', (
    tester,
  ) async {
    store.saved.add(point);
    final supervisor = SupervisorController(
      locations: store,
      clock: () => point.fecha!.add(const Duration(minutes: 5)),
    )..start();
    await tester.pump();
    expect(supervisor.age.value, const Duration(minutes: 5));
    expect(supervisor.stale.value, isTrue);
    supervisor.dispose();
  });

  testWidgets('Última posición, marcador dinámico, destino y cancelación', (
    tester,
  ) async {
    store.saved.add(point);
    final supervisor = SupervisorController(locations: store)..start();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VehicleMap(
            position: supervisor.position,
            tiles: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final map = tester.state(find.byType(FlutterMap));
    List<Marker> markers() =>
        tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers;
    expect(markers().first.point, TrackingConfig.destination);
    expect(markers().last.point, LatLng(point.latitud, point.longitud));
    store.stream.add(
      LocationRecord(
        id: 2,
        latitud: -0.23,
        longitud: -78.21,
        fecha: DateTime.utc(2026, 1, 2),
      ),
    );
    store.stream.add(point);
    await tester.pumpAndSettle();
    expect(markers().last.point, const LatLng(-0.23, -78.21));
    expect(markers().first.point, TrackingConfig.destination);
    expect(tester.state(find.byType(FlutterMap)), same(map));
    await tester.pumpWidget(const SizedBox.shrink());
    supervisor.dispose();
    expect(store.stream.hasListener, isFalse);
  });
}
