// dart format width=80

/// GENERATED CODE - DO NOT MODIFY BY HAND
/// *****************************************************
///  FlutterGen
/// *****************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: deprecated_member_use,directives_ordering,implicit_dynamic_list_literal,unnecessary_import

import 'package:flutter/widgets.dart';

class $AssetsImagesGen {
  const $AssetsImagesGen();

  /// File path: assets/images/Dustbin photograph.png
  AssetGenImage get dustbinPhotograph =>
      const AssetGenImage('assets/images/Dustbin photograph.png');

  /// File path: assets/images/recycle-bin.png
  AssetGenImage get recycleBin =>
      const AssetGenImage('assets/images/recycle-bin.png');

  /// List of all assets
  List<AssetGenImage> get values => [dustbinPhotograph, recycleBin];
}

class $AssetsSvgsGen {
  const $AssetsSvgsGen();

  /// File path: assets/svgs/dustbin-marker.svg
  String get dustbinMarker => 'assets/svgs/dustbin-marker.svg';

  /// File path: assets/svgs/dustbin.svg
  String get dustbin => 'assets/svgs/dustbin.svg';

  /// File path: assets/svgs/location-icon.svg
  String get locationIcon => 'assets/svgs/location-icon.svg';

  /// File path: assets/svgs/map-pin copy.svg
  String get mapPinCopy => 'assets/svgs/map-pin copy.svg';

  /// File path: assets/svgs/map-pin.svg
  String get mapPin => 'assets/svgs/map-pin.svg';

  /// File path: assets/svgs/recenter-logo.svg
  String get recenterLogo => 'assets/svgs/recenter-logo.svg';

  /// File path: assets/svgs/selected-dustbin.svg
  String get selectedDustbin => 'assets/svgs/selected-dustbin.svg';

  /// File path: assets/svgs/shield-check.svg
  String get shieldCheck => 'assets/svgs/shield-check.svg';

  /// File path: assets/svgs/user-location.svg
  String get userLocation => 'assets/svgs/user-location.svg';

  /// List of all assets
  List<String> get values => [
        dustbinMarker,
        dustbin,
        locationIcon,
        mapPinCopy,
        mapPin,
        recenterLogo,
        selectedDustbin,
        shieldCheck,
        userLocation
      ];
}

abstract final class Assets {
  static const $AssetsImagesGen images = $AssetsImagesGen();
  static const $AssetsSvgsGen svgs = $AssetsSvgsGen();
}

class AssetGenImage {
  const AssetGenImage(
    this._assetName, {
    this.size,
    this.flavors = const {},
    this.animation,
  });

  final String _assetName;

  final Size? size;
  final Set<String> flavors;
  final AssetGenImageAnimation? animation;

  Image image({
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? scale,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    bool gaplessPlayback = true,
    bool isAntiAlias = false,
    String? package,
    FilterQuality filterQuality = FilterQuality.medium,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return Image.asset(
      _assetName,
      key: key,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      scale: scale,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      package: package,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  ImageProvider provider({
    AssetBundle? bundle,
    String? package,
  }) {
    return AssetImage(
      _assetName,
      bundle: bundle,
      package: package,
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}

class AssetGenImageAnimation {
  const AssetGenImageAnimation({
    required this.isAnimation,
    required this.duration,
    required this.frames,
  });

  final bool isAnimation;
  final Duration duration;
  final int frames;
}
