import 'package:dustbin_finder/framework/repository/dustbin/model/dustbin_model.dart';
import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class HomeMap extends StatefulWidget {
  final Position userLocation;
  final List<Dustbin> dustbins;
  const HomeMap(
      {super.key, required this.userLocation, required this.dustbins});

  @override
  State<HomeMap> createState() => _HomeMapState();
}

class _HomeMapState extends State<HomeMap> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final currentLocation =
        LatLng(widget.userLocation.latitude, widget.userLocation.longitude);

    return FlutterMap(
        options: MapOptions(initialCenter: currentLocation, initialZoom: 16),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: "com.example.dustbin_finder",
          ),
          MarkerLayer(markers: [
            Marker(
              point: currentLocation,
              width: 60,
              height: 60,
              alignment: Alignment.center,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.clrBlue4C809B.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  Assets.svgs.userLocation,
                  width: 20,
                  height: 20,
                ),
              ),
            ),
            ...List.generate(
              widget.dustbins.length,
              (index) {
                final dustbin = widget.dustbins[index];
                return Marker(
                  point: LatLng(dustbin.latitude, dustbin.longitude),
                  child: SvgPicture.asset(
                    Assets.svgs.dustbinMarker,
                    width: 20,
                    height: 20,
                  ),
                );
              },
            )
          ])
        ]);
  }
}
