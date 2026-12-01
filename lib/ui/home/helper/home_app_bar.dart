import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/framework/utils/app_strings.dart';
import 'package:dustbin_finder/gen/assets.gen.dart';
import 'package:dustbin_finder/ui/utils/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;
  final String userAddress;
  final String? userImageUrl;

  const HomeAppBar({
    super.key,
    this.userName = "Yash",
    this.userImageUrl,
    required this.userAddress,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 3,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: SvgPicture.asset(Assets.svgs.locationIcon),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppStrings.yourNeighbourHood.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.greyTextColor,
            ),
          ),
          Text(
            userAddress,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryTextColor,
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Center(
            child: UserAvatar(
              name: userName,
              imageUrl: userImageUrl,
              size: 40.0,
            ),
          ),
        ),
      ],
      toolbarHeight: preferredSize.height,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64.0);
}
