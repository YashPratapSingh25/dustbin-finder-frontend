
import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DustbinMarker extends StatelessWidget {
  final bool isSelected;
  final VoidCallback? onTap;

  const DustbinMarker({
    super.key,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.clrWhite,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          Assets.svgs.dustbin,
          width: 17,
          height: 17,
          colorFilter: ColorFilter.mode(
            isSelected ? AppColors.clrWhite : AppColors.primary,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
