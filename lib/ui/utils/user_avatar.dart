import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? assetPath;
  final String name;
  final double size;
  final Color backgroundColor;
  final Color textColor;
  final TextStyle? textStyle;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.assetPath,
    required this.name,
    this.size = 40.0,
    this.backgroundColor = AppColors.clrOrangeF3E8C8,
    this.textColor = AppColors.clrBrown79642F,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Container(
        decoration: BoxDecoration(
          color: (_isImageProvided()) ? Colors.transparent : backgroundColor,
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: _buildChild(),
        ),
      ),
    );
  }

  bool _isImageProvided() {
    return (imageUrl != null && imageUrl!.isNotEmpty) || 
           (assetPath != null && assetPath!.isNotEmpty);
  }

  Widget _buildChild() {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: size * 0.4,
              height: size * 0.4,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildInitialsWidget(),
      );
    } else if (assetPath != null && assetPath!.isNotEmpty) {
      return Image.asset(
        assetPath!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitialsWidget(),
      );
    } else {
      return _buildInitialsWidget();
    }
  }

  Widget _buildInitialsWidget() {
    return Center(
      child: Text(
        _getInitials(name),
        style: textStyle ??
            TextStyle(
              color: textColor,
              fontSize: size * 0.38,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  String _getInitials(String fullName) {
    if (fullName.trim().isEmpty) return '';
    
    List<String> nameParts = fullName.trim().split(RegExp(r'\s+'));
    if (nameParts.length == 1) {
      return nameParts[0].substring(0, 1).toUpperCase();
    } else {
      return '${nameParts[0][0]}${nameParts[nameParts.length - 1][0]}'.toUpperCase();
    }
  }
}