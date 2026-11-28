import 'explore_preferences.dart';

class RouteRequest {
  const RouteRequest({
    required this.activity,
    required this.distanceKm,
    required this.preferences,
    this.latitude,
    this.longitude,
    this.manualAddress,
  });

  final ActivityMode activity;
  final double distanceKm;
  final Set<RoutePreference> preferences;
  final double? latitude;
  final double? longitude;
  final String? manualAddress;
}
