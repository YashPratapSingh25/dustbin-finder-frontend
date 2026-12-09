import 'package:dustbin_finder/framework/controller/dustbin_controller.dart';
import 'package:dustbin_finder/framework/controller/home_map_controller.dart';
import 'package:dustbin_finder/framework/controller/user_location_controller.dart';
import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/framework/utils/app_strings.dart';
import 'package:dustbin_finder/ui/home/helper/home_dustbin_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Skeleton loading state
Widget _buildLoadingState() {
  return SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Container(
          height: 24,
          width: 190,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 14,
          width: 130,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate(
          3,
          (index) => _buildSkeletonCard(),
        ),
      ],
    ),
  );
}

Widget _buildSkeletonCard() {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          height: 85,
          width: 85,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _skeletonLine(width: 140, height: 15),
              const SizedBox(height: 12),
              _skeletonLine(width: 100, height: 11),
              const SizedBox(height: 10),
              _skeletonLine(width: 120, height: 11),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _skeletonLine({
  required double width,
  required double height,
}) {
  return Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: Colors.grey.shade200,
      borderRadius: BorderRadius.circular(6),
    ),
  );
}

Widget _buildEmptyState({
  required IconData icon,
  required String title,
  required String subtitle,
  required String buttonText,
  required VoidCallback onRetry,
}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 110,
            width: 110,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 52,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryTextColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.greyTextColor,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 180,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class HomeListing extends ConsumerWidget {
  final ScrollController scrollController;


  const HomeListing({super.key, required this.scrollController,});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dustbinWatch = ref.watch(dustbinProvider);
    final dustbins = dustbinWatch.fetchDustbinsState.success?.result ?? [];
    final userLocationWatch = ref.watch(userLocationProvider);

    if (dustbinWatch.fetchDustbinsState.isLoading) {
      return _buildLoadingState();
    }

    if (dustbinWatch.fetchDustbinsState.errorMessage != null) {
      return _buildEmptyState(
        icon: Icons.cloud_off_outlined,
        title: AppStrings.dustbinLoadErrorTitle,
        subtitle:
            AppStrings.dustbinLoadErrorSubtitle,
        buttonText: AppStrings.tryAgain,
        onRetry: () {
          dustbinWatch.fetchNearbyDustbins(userLocationWatch.userLatLng);
        },
      );
    }

    if (dustbins.isEmpty) {
      return _buildEmptyState(
        icon: Icons.delete_outline_rounded,
        title: AppStrings.noDustbinsTitle,
        subtitle:
            AppStrings.noDustbinsSubtitle,
        buttonText: AppStrings.refresh,
        onRetry: () {
          dustbinWatch.fetchNearbyDustbins(userLocationWatch.userLatLng);
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () => dustbinWatch.fetchNearbyDustbins(userLocationWatch.userLatLng),
      child: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 24,
                bottom: 8,
              ),
              child: Row(
                children: [
                  Text(
                    AppStrings.aBitWithinReach,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryTextColor,
                    ),
                  ),
                  Spacer(),
                  Text(
                    AppStrings.nearest,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                AppStrings.dustbinsNearby(dustbins.length),
                style: const TextStyle(color: AppColors.greyTextColor),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: List.generate(dustbins.length, (index) {
                  final dustbin = dustbins[index];
      
                  return GestureDetector(
                    onTap: () {
                      dustbinWatch.updateSelectedDustbin(dustbin.id);
                      ref.read(homeMapProvider).fitCamera(ref, dustbin.latitude, dustbin.longitude);
                    },
                    child: HomeDustbinCard(
                      key: dustbinWatch.dustbinKeyMap[dustbin.id],
                      imageUrl: dustbin.photoUrls.isNotEmpty
                          ? dustbin.photoUrls.first
                          : null,
                      dustbinName: dustbin.name,
                      distanceInM: dustbin.distanceInM,
                      confideneScore: dustbin.confidenceScore,
                      reportCount: dustbin.reportCount,
                      lastVerified: dustbin.lastVerifiedAt,
                      isSelected: dustbin.id == dustbinWatch.selectedDustbinId,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
