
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
  const HomeMap({super.key});

  @override
  ConsumerState<HomeMap> createState() => _HomeMapState();
}

class _HomeMapState extends ConsumerState<HomeMap>
    with TickerProviderStateMixin {

  @override
  void initState() {
    super.initState();

    ref.read(homeMapProvider).initialize(this, ref);
  }

  @override
  void dispose() {
    ref.read(homeMapProvider).disposeAnimation();
    super.dispose();
  }

  List<LatLng> getAnimatedRoutePoints(
    List<LatLng> points,
    double progress,
  ) {
    if (points.length < 2) return points;

    if (progress >= 1) return points;

    if (progress <= 0) {
      return [points.first, points.first];
    }

    final distance = const Distance();

    final segmentDistances = <double>[];
    double totalDistance = 0;

    for (int i = 0; i < points.length - 1; i++) {
      final segmentDistance = distance.as(
        LengthUnit.Meter,
        points[i],
        points[i + 1],
      );

      segmentDistances.add(segmentDistance);
      totalDistance += segmentDistance;
    }

    final targetDistance = totalDistance * progress;

    double traversedDistance = 0;
    final animatedPoints = <LatLng>[points.first];

    for (int i = 0; i < segmentDistances.length; i++) {
      final segmentDistance = segmentDistances[i];

      if (traversedDistance + segmentDistance >= targetDistance) {
        final remainingDistance =
            targetDistance - traversedDistance;

        final fraction = segmentDistance == 0
            ? 0.0
            : (remainingDistance / segmentDistance)
                .clamp(0.0, 1.0);

        final start = points[i];
        final end = points[i + 1];

        animatedPoints.add(
          LatLng(
            start.latitude +
                (end.latitude - start.latitude) * fraction,
            start.longitude +
                (end.longitude - start.longitude) * fraction,
          ),
        );

        break;
      }

      animatedPoints.add(points[i + 1]);
      traversedDistance += segmentDistance;
    }

    return animatedPoints;
  }

  @override
  Widget build(BuildContext context) {
    final userLocationWatch = ref.watch(userLocationProvider);
    final homeMapController = ref.watch(homeMapProvider);
    final dustbinWatch = ref.watch(dustbinProvider);

    final currentLocation = LatLng(
      userLocationWatch.userLatLng!.latitude,
      userLocationWatch.userLatLng!.longitude,
    );

    return Stack(
      children: [
        FlutterMap(
          mapController: homeMapController.mapController,
          options: MapOptions(
            initialCenter: currentLocation,
            initialZoom: 17,
            interactionOptions: const InteractionOptions(
              // Keep all interactions except the rotate interaction
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: "com.example.dustbin_finder",
            ),

            // Animated route preview and actual route.
            AnimatedBuilder(
              animation: homeMapController,
              builder: (context, child) {
                final selectedDustbin =
                    dustbinWatch.selectedDustbin;

                if (selectedDustbin == null) {
                  return const SizedBox.shrink();
                }

                final destination = LatLng(
                  selectedDustbin.latitude,
                  selectedDustbin.longitude,
                );

                final isLoading =
                    homeMapController.isRouteLoading;

                final routeCoordinates = dustbinWatch
                    .dustbinDirectionState.success?.result;

                final routePoints = routeCoordinates
                        ?.map(
                          (point) => LatLng(
                            point[0],
                            point[1],
                          ),
                        )
                        .toList() ??
                    <LatLng>[];

                final curvePoints =
                    MapCurveHelper.generateCurve(
                  start: currentLocation,
                  end: destination,
                  curvature: 0.25,
                );

                return PolylineLayer<Object>(
                  polylines: [
                    // Curved pulsing preview.
                    if (isLoading || routePoints.isNotEmpty)
                      Polyline<Object>(
                        points: curvePoints,
                        strokeWidth: 2.5 +
                            (homeMapController.pulseValue * 1.5),
                        color: AppColors.clrBlack.withValues(
                          alpha: isLoading
                              ? 0.25 +
                                  (homeMapController.pulseValue * 0.75)
                              : 1 -
                                  homeMapController.routeProgress,
                        ),
                      ),

                    // Actual route, progressively revealed.
                    if (routePoints.length >= 2 && !isLoading)
                      Polyline<Object>(
                        points: getAnimatedRoutePoints(
                          routePoints,
                          homeMapController.routeProgress,
                        ),
                        strokeWidth: 5,
                        color: AppColors.clrBlue4C809B.withValues(
                          alpha: homeMapController.routeProgress,
                        ),
                      ),
                  ],
                );
              },
            ),

            MarkerLayer(
              markers: [
                // User location marker.
                Marker(
                  point: currentLocation,
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.clrBlue4C809B.withValues(
                        alpha: 0.13,
                      ),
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

                // Dustbin markers.
                ...List.generate(
                  dustbinWatch.fetchDustbinsState.success
                          ?.result.length ??
                      0,
                  (index) {
                    final dustbin = dustbinWatch
                        .fetchDustbinsState.success!
                        .result[index];

                    return Marker(
                      point: LatLng(
                        dustbin.latitude,
                        dustbin.longitude,
                      ),
                      child: DustbinMarker(
                        isSelected:
                            dustbinWatch.selectedDustbinId ==
                                dustbin.id,
                        onTap: () {
                          // Selection listener in HomeMapController
                          // handles camera, API request and animation.
                          dustbinWatch.updateSelectedDustbin(
                            dustbin.id,
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // Recenter button.
        Positioned(
          bottom: 20,
          right: 20,
          child: InkWell(
            onTap: () {
              dustbinWatch.updateSelectedDustbin(null);

              homeMapController.moveMap(
                userLocationWatch.userLatLng!.latitude,
                userLocationWatch.userLatLng!.longitude,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.clrWhite,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SvgPicture.asset(
                Assets.svgs.recenterLogo,
                height: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
