import 'package:dustbin_finder/framework/core/di/injection.dart';
import 'package:dustbin_finder/framework/utils/app_enums.dart';
import 'package:dustbin_finder/framework/utils/app_strings.dart';
import 'package:dustbin_finder/framework/utils/ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

final userLocationProvider = ChangeNotifierProvider(
  (ref) => getIt<UserLocationController>(),
);

@injectable
class UserLocationController extends ChangeNotifier {
  final Geocoding _geocoding = Geocoding();

  Position? userLatLng;
  String? userAddress;

  final UiState userLocationState = UiState();

  bool isPermissionSheetOpen = false;
  bool navigatingFromSettings = false;
  bool isNavigatingToHomeYet = false;

  void toggleSheetState({required bool isOpen}) {
    isPermissionSheetOpen = isOpen;
  }

  LocationPermissionStatus permissionStatus = LocationPermissionStatus.unknown;

  void updateNavigatingFromSettings({required bool navigating}) {
    navigatingFromSettings = navigating;
  }

  void updateNavigatingToHome({required bool navigating}) {
    isNavigatingToHomeYet = navigating;
    notifyListeners();
  }

  Future <void> handleLocationPermission () async {
    late LocationPermission locationPermission;

    locationPermission = await Geolocator.requestPermission();
    
    if (locationPermission == LocationPermission.denied) {
      permissionStatus = LocationPermissionStatus.denied;
      notifyListeners();
      return;
    } else if (locationPermission == LocationPermission.deniedForever) {
      permissionStatus = LocationPermissionStatus.deniedForever;
      notifyListeners();
      return;
    } 

    final locationAccuracy = await Geolocator.getLocationAccuracy();

    if (locationAccuracy != LocationAccuracyStatus.precise) {
      permissionStatus = LocationPermissionStatus.inaccurate;
      notifyListeners();
      return;
    }

    final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isServiceEnabled) {
      permissionStatus = LocationPermissionStatus.serviceDisabled;
      notifyListeners();
      return;
    }

    permissionStatus = LocationPermissionStatus.granted;
    notifyListeners();
    return;
  }

  Future<bool> getUserLocation() async {
    try {
      if (permissionStatus != LocationPermissionStatus.granted) return false;

      userLatLng = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      try {
        final placemarks = await _geocoding.placemarkFromCoordinates(
          userLatLng!.latitude,
          userLatLng!.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          userAddress = [
            place.subLocality,
            place.locality,
            place.administrativeArea,
            place.country,
          ].where((e) => e != null && e.isNotEmpty).join(', ');
        }
      } catch (_) {
        userAddress = null;
      }

      userLocationState.errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      userLocationState.errorMessage = AppStrings.unableToFetchLocation;
      notifyListeners();
      return false;
    }
  }
}
