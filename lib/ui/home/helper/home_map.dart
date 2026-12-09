import 'package:dustbin_finder/framework/controller/dustbin_controller.dart';
import 'package:dustbin_finder/framework/controller/home_map_controller.dart';
import 'package:dustbin_finder/framework/controller/user_location_controller.dart';
import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/gen/assets.gen.dart';
import 'package:dustbin_finder/ui/home/helper/dustbin_marker.dart';
import 'package:dustbin_finder/ui/utils/map_curve_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:latlong2/latlong.dart';

class HomeMap extends ConsumerStatefulWidget {

  const HomeMap({super.key,});

  @override
  ConsumerState<HomeMap> createState() => _HomeMapState();
}

class _HomeMapState extends ConsumerState<HomeMap> with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    ref.read(homeMapProvider).initialize(this);
  }

  @override
  Widget build(BuildContext context) {
    final userLocationWatch = ref.watch(userLocationProvider);
    final homeMapController = ref.watch(homeMapProvider);
    final dustbinWatch = ref.watch(dustbinProvider);

    final currentLocation = LatLng(userLocationWatch.userLatLng!.latitude, userLocationWatch.userLatLng!.longitude);

    // Flutter Map doesn't directly provide a dotted stroke style for Polyline, so generate small individual segments.
    List<Polyline<Object>> createDottedLine(List<LatLng> points) {
      final polylines = <Polyline<Object>>[];

      for (int i = 0; i < points.length - 1; i += 2) {
        polylines.add(
          Polyline<Object>(
            points: [points[i], points[i + 1]],
            strokeWidth: 2.5,
            color: AppColors.clrBlack,
          ),
        );
      }

      return polylines;
    }


    return Stack(
      children: [
            FlutterMap(
            mapController: homeMapController.mapController,
            options: MapOptions(initialCenter: currentLocation, initialZoom: 17),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: "com.example.dustbin_finder",
              ),

              PolylineLayer<Object>(
                polylines: dustbinWatch.selectedDustbin == null
                    ? <Polyline<Object>>[]
                    : createDottedLine(
                        MapCurveHelper.generateCurve(
                          start: currentLocation,
                          end: LatLng(
                            dustbinWatch.selectedDustbin!.latitude,
                            dustbinWatch.selectedDustbin!.longitude,
                          ),
                          curvature: 0.25,
                        ),
                      ),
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
                  dustbinWatch.fetchDustbinsState.success?.result.length ?? 0,
                  (index) {
                    final dustbin = dustbinWatch.fetchDustbinsState.success!.result[index];
                    return Marker(
                      point: LatLng(dustbin.latitude, dustbin.longitude),
                      child: DustbinMarker(
                        isSelected: dustbinWatch.selectedDustbinId == dustbin.id,
                        onTap: () {
                          dustbinWatch.updateSelectedDustbin(dustbin.id);
                          homeMapController.fitCamera(ref, dustbin.latitude, dustbin.longitude);
                        }
                      ),
                    );
                  },
                )
              ])
            ]),

            // Recenter logo
            Positioned(
              bottom: 20,
              right: 20,
              child: InkWell(
                onTap: () {
                  dustbinWatch.updateSelectedDustbin(null);
                  homeMapController.moveMap(userLocationWatch.userLatLng!.latitude, userLocationWatch.userLatLng!.longitude);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.clrWhite,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SvgPicture.asset(
                    Assets.svgs.recenterLogo,
                    height: 24  ,
                  )
                ),
              )
            )
          ],
    );
  }
}
