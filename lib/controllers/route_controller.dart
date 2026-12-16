import 'package:flutter/foundation.dart';

import '../models/location_record.dart';
import '../models/route_info.dart';
import '../services/route_service.dart';

class RouteController extends ChangeNotifier {
  RouteController(this.position, {RouteService? service})
    : _service = service ?? RouteService() {
    position.addListener(_firstFix);
    _firstFix();
  }
  final ValueListenable<LocationRecord?> position;
  final RouteService _service;
  bool loading = false, failed = false, _closed = false;
  RouteInfo? result;
  DateTime? lastQuery;
  void _firstFix() {
    if (position.value?.valid != true) return;
    // Las posiciones posteriores solo mueven el marcador.
    position.removeListener(_firstFix);
    refresh();
  }

  Future<void> refresh() async {
    final origin = position.value;
    if (_closed || loading || origin == null || !origin.valid) return;
    loading = true;
    failed = false;
    lastQuery = DateTime.now();
    notifyListeners();
    try {
      final route = await _service.fetch(origin);
      if (!_closed) result = route;
    } catch (_) {
      if (!_closed) {
        result = null;
        failed = true;
      }
    } finally {
      if (!_closed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    position.removeListener(_firstFix);
    _service.dispose();
    super.dispose();
  }
}
