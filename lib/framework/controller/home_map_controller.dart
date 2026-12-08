import 'package:dustbin_finder/framework/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:injectable/injectable.dart';
import 'package:latlong2/latlong.dart';

final homeMapProvider = ChangeNotifierProvider((ref) => getIt<HomeMapController>(),);

@injectable
class HomeMapController extends ChangeNotifier {
  MapController mapController = MapController();

  void moveMap(double latitude, double longitude, [double? zoom]) {
    mapController.move(LatLng(latitude, longitude), zoom ?? 17);
  }
}