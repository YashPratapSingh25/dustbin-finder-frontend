import 'package:dustbin_finder/framework/controller/user_location_controller.dart';
import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/framework/utils/app_enums.dart';
import 'package:dustbin_finder/framework/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationPermissionBottomSheet extends ConsumerWidget {
  final VoidCallback onAction;

  const LocationPermissionBottomSheet({
    super.key,
    required this.onAction,
  });

  String _title(LocationPermissionStatus status) {
    switch (status) {
      case LocationPermissionStatus.deniedForever:
        return AppStrings.locationPermissionRequiredTitle;
      case LocationPermissionStatus.inaccurate:
        return AppStrings.preciseLocationRequired;
      case LocationPermissionStatus.serviceDisabled:
        return AppStrings.locationServiceDisabledTitle;
      case LocationPermissionStatus.denied:
      case LocationPermissionStatus.unknown:
      case LocationPermissionStatus.granted:
        return AppStrings.locationPermissionTitle;
    }
  }

  String _description(LocationPermissionStatus status) {
    switch (status) {
      case LocationPermissionStatus.deniedForever:
        return AppStrings.locationPermissionPermanentlyDenied;
      case LocationPermissionStatus.inaccurate:
        return AppStrings.preciseLocationSubtitle;
      case LocationPermissionStatus.serviceDisabled:
        return AppStrings.locationServiceDisabledSubtitle;
      case LocationPermissionStatus.denied:
      case LocationPermissionStatus.unknown:
      case LocationPermissionStatus.granted:
        return AppStrings.locationPermissionSubtitle;
    }
  }

  String _buttonText(LocationPermissionStatus status) {
    switch (status) {
      case LocationPermissionStatus.deniedForever:
        return AppStrings.openAppSettings;
      case LocationPermissionStatus.inaccurate:
        return AppStrings.enablePreciseLocation;
      case LocationPermissionStatus.serviceDisabled:
        return AppStrings.enableLocation;
      case LocationPermissionStatus.denied:
      case LocationPermissionStatus.unknown:
      case LocationPermissionStatus.granted:
        return AppStrings.grantPermission;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch only the status so the sheet rebuilds when it changes.
    final status = ref.watch(
      userLocationProvider.select((controller) => controller.permissionStatus),
    );

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        decoration: const BoxDecoration(
          color: AppColors.scaffoldColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bottom sheet indicator
            Container(
              height: 5,
              width: 42,
              decoration: BoxDecoration(
                color: AppColors.clrGreenB9CDBD,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 28),

            // Location icon
            Container(
              height: 100,
              width: 100,
              decoration: const BoxDecoration(
                color: AppColors.clrEAF0E6,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
                size: 52,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              _title(status),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryTextColor,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              _description(status),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.greyTextColor,
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.clrWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  _buttonText(status),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              AppStrings.locationPrivacyNote,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.greyTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}