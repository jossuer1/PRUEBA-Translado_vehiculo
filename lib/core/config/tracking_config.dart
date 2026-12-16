import 'package:latlong2/latlong.dart';

abstract final class TrackingConfig {
  static const destination = LatLng(-0.2105, -78.1910);
  static const interval = Duration(seconds: 15);
}
