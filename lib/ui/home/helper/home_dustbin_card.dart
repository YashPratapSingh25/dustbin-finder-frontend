import 'package:cached_network_image/cached_network_image.dart';
import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/framework/utils/app_strings.dart';
import 'package:dustbin_finder/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class HomeDustbinCard extends StatelessWidget {
  final String? imageUrl;
  final double? distanceInM;
  final String? dustbinName;
  final int? confideneScore;
  final int? reportCount;
  final DateTime? lastVerified;
  final bool isSelected;
  const HomeDustbinCard(
      {super.key,
      this.imageUrl,
      this.distanceInM,
      this.dustbinName,
      this.confideneScore,
      this.reportCount,
      this.lastVerified,
      this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Card(
        elevation: isSelected ? 5 : 1,
        color: AppColors.clrWhite,
        shape: ContinuousRectangleBorder(
            side: BorderSide(color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.25), width: 2),
            borderRadius: BorderRadius.circular(24.0),
          ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            spacing: 8,
            children: [
              /// Image
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl: imageUrl ?? '',
                  height: MediaQuery.heightOf(context) * 0.1,
                  width: MediaQuery.heightOf(context) * 0.1
                ),
              ),

              Expanded(
                child: Column(
                  spacing: 2,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dustbinName ?? "-",
                      style: const TextStyle(
                          color: AppColors.primaryTextColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    Text(
                      AppStrings.routeDistance(distanceInM?.toInt() ?? 0),
                      style: const TextStyle(
                        color: AppColors.greyTextColor,
                      ),
                    ),
                    Row(
                      spacing: 4,
                      children: [
                        SvgPicture.asset(Assets.svgs.shieldCheck),
                        Text(
                          "${confideneScore?.toString() ?? "50"}%",
                          style: const TextStyle(
                            color: AppColors.primary,
                          ),
                        ),
                        const Text(
                          AppStrings.dotSeparater,
                          style: TextStyle(
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          AppStrings.verifications(reportCount ?? 1),
                          style: const TextStyle(
                            color: AppColors.greyTextColor,
                          ),
                        )
                      ],
                    ),
                    Text(
                      lastVerified == null ?
                        "Not yet verified" :
                        // TODO Add fuzzy time
                        "Verified ${lastVerified?.toIso8601String()} ago",
                      style: const TextStyle(
                          color: AppColors.greyTextColor, fontSize: 12),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
