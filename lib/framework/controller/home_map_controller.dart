
import 'package:dustbin_finder/framework/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:injectable/injectable.dart';

import 'package:dustbin_finder/framework/controller/dustbin_controller.dart';
import 'package:dustbin_finder/framework/controller/user_location_controller.dart';

final homeMapProvider = ChangeNotifierProvider(
  (ref) => getIt<HomeMapController>(),
);

@injectable
class HomeMapController extends ChangeNotifier {
  late AnimatedMapController _animatedMapController;

  late AnimationController _pulseController;
  late AnimationController _routeController;

  late DustbinController _dustbinController;
  late WidgetRef _ref;

  bool _isInitialized = false;

  String? _previousSelectedDustbinId;
  int _selectionRequestId = 0;

  double get pulseValue => _pulseController.value;

  double get routeProgress => _routeController.value;

  bool get isRouteLoading =>
      _dustbinController.dustbinDirectionState.isLoading;

  MapController get mapController =>
      _animatedMapController.mapController;

  void initialize(TickerProvider vsync, WidgetRef ref) {
    if (_isInitialized) return;

    _ref = ref;
    _dustbinController = ref.read(dustbinProvider);

    _animatedMapController = AnimatedMapController(
      vsync: vsync,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      cancelPreviousAnimations: true,
    );

    _pulseController = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 900),
    );

    _routeController = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 700),
    );

    // Rebuild HomeMap whenever either animation changes.
    _pulseController.addListener(notifyListeners);
    _routeController.addListener(notifyListeners);

    // Observe dustbin selection changes.
    _previousSelectedDustbinId =
        _dustbinController.selectedDustbinId;

    _dustbinController.addListener(_onDustbinSelectionChanged);

    _isInitialized = true;
  }

  void _onDustbinSelectionChanged() {
    final selectedDustbinId =
        _dustbinController.selectedDustbinId;

    // Ignore notifications unrelated to selection changes.
    if (selectedDustbinId == _previousSelectedDustbinId) {
      return;
    }

    _previousSelectedDustbinId = selectedDustbinId;

    if (selectedDustbinId == null) {
      _clearRoutePreview();
      return;
    }

    final selectedDustbin =
        _dustbinController.selectedDustbin;

    if (selectedDustbin == null) return;

    _startRoutePreview(
      selectedDustbinId,
      selectedDustbin.latitude,
      selectedDustbin.longitude,
    );
  }

  void _clearRoutePreview() {
    _selectionRequestId++;

    _pulseController
      ..stop()
      ..reset();

    _routeController
      ..stop()
      ..reset();

    notifyListeners();
  }

  Future<void> _startRoutePreview(
    String dustbinId,
    double dustbinLatitude,
    double dustbinLongitude,
  ) async {
    final requestId = ++_selectionRequestId;

    // Reset the previous route animation.
    _routeController
      ..stop()
      ..reset();

    // Start the curved loading preview.
    _pulseController
      ..reset()
      ..repeat(reverse: true);

    // Start camera movement and API request concurrently.
    await Future.wait([
      fitCamera(
        _ref,
        dustbinLatitude,
        dustbinLongitude,
      ),
      _dustbinController.fetchDustbinDirection(
        _ref,
        dustbinLatitude,
        dustbinLongitude,
      ),
    ]);

    // Ignore outdated requests.
    if (requestId != _selectionRequestId ||
        _dustbinController.selectedDustbinId != dustbinId) {
      return;
    }

    // Stop the loading animation.
    _pulseController
      ..stop()
      ..value = 1;

    final routePoints =
        _dustbinController.dustbinDirectionState.success?.result;

    if (routePoints == null || routePoints.length < 2) {
      notifyListeners();
      return;
    }

    // Progressively draw the actual route.
    await _routeController.forward(from: 0);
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

  Future<void> fitCamera(
    WidgetRef ref,
    double dustbinLatitude,
    double dustbinLongitude,
  ) async {
    if (!_isInitialized) return;

    final userPosition =
        ref.read(userLocationProvider).userLatLng;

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
          horizontal: 120,
          vertical: 120,
        ),
        maxZoom: 19,
        minZoom: 12,
      ),
    );
  }

  void stopAnimations() {
    if (!_isInitialized) return;

    _animatedMapController.stopAnimations();

    _pulseController.stop();
    _routeController.stop();
  }

  void disposeAnimation() {
    if (!_isInitialized) return;

    _selectionRequestId++;

    _dustbinController.removeListener(
      _onDustbinSelectionChanged,
    );

    _pulseController
      ..removeListener(notifyListeners)
      ..dispose();

    _routeController
      ..removeListener(notifyListeners)
      ..dispose();

    _animatedMapController.dispose();

    _isInitialized = false;
  }
}
