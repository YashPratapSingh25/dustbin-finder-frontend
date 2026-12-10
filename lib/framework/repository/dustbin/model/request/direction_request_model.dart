class DirectionRequestModel {
  final double userLatitude;
  final double userLongitude;
  final double dustbinLatitude;
  final double dustbinLongitude;

  DirectionRequestModel({
    required this.userLatitude, 
    required this.userLongitude, 
    required this.dustbinLatitude, 
    required this.dustbinLongitude
  });
}