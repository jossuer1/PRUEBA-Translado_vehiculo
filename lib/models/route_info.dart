import 'package:latlong2/latlong.dart';

class RouteInfo {
  const RouteInfo({
    required this.meters,
    required this.seconds,
    required this.points,
  });
  final double meters;
  final double seconds;
  final List<LatLng> points;

  double get kilometers => meters / 1000;
  String get distanceLabel =>
      '${kilometers.toStringAsFixed(2).replaceFirst('.', ',')} km';
  String get durationLabel {
    final minutes = (seconds / 60).ceil();
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final remaining = minutes % 60;
    return remaining == 0 ? '$hours h' : '$hours h $remaining min';
  }
}
