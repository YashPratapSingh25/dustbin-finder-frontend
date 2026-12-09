
import 'package:latlong2/latlong.dart';

class MapCurveHelper {
  static List<LatLng> generateCurve({
    required LatLng start,
    required LatLng end,
    double curvature = 0.25,
    int segments = 60,
  }) {
    final dx = end.longitude - start.longitude;
    final dy = end.latitude - start.latitude;

    final midLat = (start.latitude + end.latitude) / 2;
    final midLng = (start.longitude + end.longitude) / 2;

    // Always curve towards the top of the map (north).
    final controlPoint = LatLng(
      midLat + dx.abs() * curvature,
      midLng - dy * curvature,
    );

    final points = <LatLng>[];

    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final inverseT = 1 - t;

      final lat =
          inverseT * inverseT * start.latitude +
          2 * inverseT * t * controlPoint.latitude +
          t * t * end.latitude;

      final lng =
          inverseT * inverseT * start.longitude +
          2 * inverseT * t * controlPoint.longitude +
          t * t * end.longitude;

      points.add(LatLng(lat, lng));
    }

    return points;
  }
}
