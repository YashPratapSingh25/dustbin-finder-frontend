
import 'package:dustbin_finder/framework/controller/user_location_controller.dart';
import 'package:dustbin_finder/framework/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:injectable/injectable.dart';
import 'package:latlong2/latlong.dart';

final homeMapProvider = ChangeNotifierProvider(
  (ref) => getIt<HomeMapController>(),
);

@injectable
class HomeMapController extends ChangeNotifier {
  late AnimatedMapController _animatedMapController;

  bool _isInitialized = false;

  MapController get mapController =>
      _animatedMapController.mapController;

  void initialize(TickerProvider vsync) {
    if (_isInitialized) return;

    _animatedMapController = AnimatedMapController(
      vsync: vsync,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      cancelPreviousAnimations: true,
    );
    _isInitialized = true;
  }

  Future<void> moveMap(
    double latitude,
    double longitude, [
    double? zoom,
  ]) async {
    if (!_isInitialized) return;

    await _animatedMapController.animateTo(
      dest: LatLng(latitude, longitude),
      zoom: zoom ?? 17,
    );
  }

  // Animates the camera to fit both user and selected dustbin.
  Future<void> fitCamera(
    WidgetRef ref,
    double dustbinLatitude,
    double dustbinLongitude,
  ) async {
    if (!_isInitialized) return;

    final userPosition = ref.read(userLocationProvider).userLatLng;

    if (userPosition == null) return;

    final bounds = LatLngBounds.fromPoints([
      LatLng(
        userPosition.latitude,
        userPosition.longitude,
      ),
      LatLng(
        dustbinLatitude,
        dustbinLongitude,
      ),
    ]);

    await _animatedMapController.animatedFitCamera(
      cameraFit: CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.symmetric(
          horizontal: 75,
          vertical: 75,
        ),
        maxZoom: 19,
        minZoom: 12,
      ),
    );
  }

  void stopAnimations() {
    if (!_isInitialized) return;

    _animatedMapController.stopAnimations();
  }

  void disposeAnimation() {
    if (!_isInitialized) return;

    _animatedMapController.dispose();
    _isInitialized = false;
  }
}
