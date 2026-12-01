
import 'package:dustbin_finder/framework/controller/user_location_controller.dart';
import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/framework/utils/app_enums.dart';
import 'package:dustbin_finder/ui/home/home_page.dart';
import 'package:dustbin_finder/ui/splash/helper/location_permission_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userLocationProvider).handleLocationPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Check permission after coming from settings page
    final controller = ref.read(userLocationProvider);
    if (state == AppLifecycleState.resumed &&
        controller.navigatingFromSettings) {
      controller.handleLocationPermission();
      controller.updateNavigatingFromSettings(navigating: false);
    }
  }

  Future<void> handleLocationSheetOnAction() async {
    final controller = ref.read(userLocationProvider);
    if (controller.permissionStatus == LocationPermissionStatus.denied) {
      controller.handleLocationPermission();
    } else if (controller.permissionStatus ==
            LocationPermissionStatus.deniedForever ||
        controller.permissionStatus == LocationPermissionStatus.inaccurate) {
      await Geolocator.openAppSettings();
      controller.updateNavigatingFromSettings(navigating: true);
    } else if (controller.permissionStatus ==
        LocationPermissionStatus.serviceDisabled) {
      await Geolocator.openLocationSettings();
      controller.updateNavigatingFromSettings(navigating: true);
    }
  }

  Future<void> fetchLocationAndNavigate(BuildContext context) async {
    final controller = ref.read(userLocationProvider);

    bool shouldNavigate = await controller.getUserLocation();

    if (shouldNavigate && !controller.isNavigatingToHomeYet) {
      // Avoid multiple requests for navigation
      controller.updateNavigatingToHome(navigating: true);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(userLocationProvider, (previous, next) {
      // Show the sheet only when the user has interacted with the permission dialog
      // or if the permission is not granted.
      if (next.permissionStatus != LocationPermissionStatus.unknown &&
          next.permissionStatus != LocationPermissionStatus.granted &&
          !next.isPermissionSheetOpen) {
        next.toggleSheetState(isOpen: true);
        showModalBottomSheet(
          context: context,
          builder: (context) {
            return LocationPermissionBottomSheet(
                onAction: handleLocationSheetOnAction);
          },
        );
      } else if (next.permissionStatus == LocationPermissionStatus.granted) {
        // Close the sheet if open
        if (next.isPermissionSheetOpen) {
          Navigator.pop(context);
          next.toggleSheetState(isOpen: false);
        }
        // Fetch user location and navigate to home screen.
        fetchLocationAndNavigate(context);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 100,
                width: 100,
                child: Image.asset('assets/images/recycle-bin.png'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Dustbin Finder',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Find nearby dustbins. Keep your city clean.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.greyTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
