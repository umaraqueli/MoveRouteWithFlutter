enum LocationStatus {
  idle,
  requesting,
  granted,
  denied,
  unavailable,
  manual,
  demo,
  error
}

class LocationState {
  const LocationState({
    this.status = LocationStatus.idle,
    this.latitude,
    this.longitude,
    this.address,
    this.message,
  });

  final LocationStatus status;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String? message;

  bool get hasLocation => latitude != null && longitude != null;
}
