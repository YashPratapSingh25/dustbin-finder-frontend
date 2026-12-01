class AppStrings {
  AppStrings._();

  static const String appName = "GreenSpot";

  static const String yourNeighbourHood = "Your Neighbourhood";
  static const String dummyAddress = "Thaltej Gam, Ahmedabad, India";
  static const String aBitWithinReach = "A bin within reach";
  static const String nearest = "Nearest";

  static String dustbinsNearby(int number) =>
      "$number nearby · Every dustbin added by the community";

  static const String dummyDustbinName = "New Green PG Dustbin";
  static String routeDistance(int distanceInM) => "$distanceInM m away";
  static const String dummyConfidence = "92%";
  static const String dotSeparater = "·";
  static String verifications(int number) => "$number verifications";
  static const String lastVerifiedTime = "Verified 2h ago";
  static const String notyetVerified = "Not yet verified";

  // Loading
  static const String loadingPlaceholderTitle = "Loading nearby dustbins";

  // Dustbin listing
  static const String dustbinLoadErrorTitle = "Couldn't load nearby dustbins";

  static const String dustbinLoadErrorSubtitle =
      "Something went wrong while fetching nearby dustbins. Please try again.";

  static const String noDustbinsTitle = "No dustbins nearby";

  static const String noDustbinsSubtitle =
      "We couldn't find any dustbins around your location. Try exploring a different area!";

  static const String tryAgain = "Try again";
  static const String refresh = "Refresh";

  // Location permission
  static const String locationPermissionTitle = "Allow location access";

  static const String locationPermissionSubtitle =
      "GreenSpot needs your location to show nearby dustbins, calculate distances and help you find the nearest disposal points.";

  static const String locationPermissionDenied =
      "Location permission is required to find nearby dustbins.";

  static const String locationPermissionPermanentlyDenied =
      "Location permission is permanently denied. Please enable it from app settings to discover nearby dustbins.";

  static const String locationPermissionRequiredTitle =
      "Location permission required";

  static const String locationServiceDisabledTitle =
      "Location services are disabled";

  static const String locationServiceDisabledSubtitle =
      "Please enable your device location services so we can find dustbins around you.";

  static const String unableToFetchLocation =
      "Unable to fetch your location. Please try again.";

  static const String grantPermission = "Grant Permission";
  static const String openAppSettings = "Open App Settings";
  static const String enableLocation = "Enable Location";

  static const String locationPrivacyNote =
      "Your location is only used to find nearby dustbins.";

  static const String preciseLocationRequired = "Precise location is required";

  static const String preciseLocationSubtitle =
      "GreenSpot needs your precise location to accurately calculate distances and find nearby dustbins. Please enable precise location in app settings.";

  static const String enablePreciseLocation = "Enable Precise Location";

  static const String fetchingLocationPermission = "Fetching Location Permissions";
  static const String findingYourLocation = "Finding Your Location";
}
