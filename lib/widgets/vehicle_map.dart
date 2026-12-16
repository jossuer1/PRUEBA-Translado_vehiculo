import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/tracking_config.dart';
import '../controllers/route_controller.dart';
import '../core/theme/app_theme.dart';
import '../models/location_record.dart';

class VehicleMap extends StatefulWidget {
  const VehicleMap({
    super.key,
    required this.position,
    this.tiles,
    this.route,
    this.stale,
  });
  final ValueNotifier<bool>? stale;
  final RouteController? route;
  final ValueNotifier<LocationRecord?> position;
  final Widget? tiles;
  @override
  State<VehicleMap> createState() => _VehicleMapState();
}

class _VehicleMapState extends State<VehicleMap> {
  final map = MapController();
  bool moved = false, ready = false;
  static const destination = TrackingConfig.destination;
  LatLng coords(LocationRecord p) => LatLng(p.latitud, p.longitud);
  @override
  void initState() {
    super.initState();
    widget.position.addListener(_initialFit);
  }

  void _initialFit() {
    if (ready && !moved && widget.position.value != null) _fit();
  }

  void _fit() {
    moved = true;
    final p = widget.position.value;
    if (p == null || coords(p) == destination) {
      map.move(destination, 14);
    } else {
      map.fitCamera(
        CameraFit.coordinates(
          coordinates: [destination, coords(p)],
          padding: const EdgeInsets.all(44),
          maxZoom: 16,
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.position.removeListener(_initialFit);
    map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: FlutterMap(
        mapController: map,
        options: MapOptions(
          initialCenter: destination,
          initialZoom: 13,
          maxZoom: 19,
          onMapReady: () {
            ready = true;
            _initialFit();
          },
          onPositionChanged: (_, gesture) {
            if (gesture) moved = true;
          },
        ),
        children: [
          widget.tiles ??
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.autotrack',
                maxNativeZoom: 19,
              ),
          if (widget.route case final route?)
            ListenableBuilder(
              listenable: route,
              builder: (context, _) {
                final info = route.result;
                if (info == null) return const SizedBox.shrink();
                return PolylineLayer(
                  polylines: [
                    Polyline(
                      points: info.points,
                      strokeWidth: 5,
                      color: AppTheme.blue,
                      borderColor: Colors.white,
                      borderStrokeWidth: 2,
                    ),
                  ],
                );
              },
            ),
          ValueListenableBuilder(
            valueListenable: widget.position,
            builder: (context, point, _) => MarkerLayer(
              markers: [
                const Marker(
                  point: destination,
                  width: 42,
                  height: 42,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on,
                    color: AppTheme.red,
                    size: 42,
                    semanticLabel: 'Punto de entrega',
                  ),
                ),
                if (point != null)
                  Marker(
                    point: coords(point),
                    width: 36,
                    height: 36,
                    child: ListenableBuilder(
                      listenable: widget.stale ?? widget.position,
                      builder: (context, _) {
                        final stale = widget.stale?.value ?? false;
                        return CircleAvatar(
                          backgroundColor: stale
                              ? Colors.grey.shade700
                              : AppTheme.blue,
                          child: Icon(
                            Icons.local_shipping,
                            color: Colors.white,
                            semanticLabel: stale
                                ? 'Última ubicación conocida'
                                : 'Vehículo',
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: IconButton.filled(
              tooltip: 'Ver vehículo y destino',
              onPressed: _fit,
              icon: const Icon(Icons.center_focus_strong),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Material(
              color: Colors.white,
              child: InkWell(
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(fontSize: 11, color: AppTheme.navy),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
