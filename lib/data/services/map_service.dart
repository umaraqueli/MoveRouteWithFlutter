import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/location_state.dart';
import '../../domain/models/route_suggestion.dart';

abstract interface class MapService {
  Uri buildRouteUri(
      {required LocationState location, required RouteSuggestion route});
  Future<bool> openRoute(
      {required LocationState location, required RouteSuggestion route});
}

class GoogleMapsService implements MapService {
  @override
  Uri buildRouteUri(
      {required LocationState location, required RouteSuggestion route}) {
    final origin = location.latitude != null && location.longitude != null
        ? '${location.latitude},${location.longitude}'
        : location.address ?? 'Minha localização';
    return Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=${Uri.encodeComponent(origin)}&destination=${Uri.encodeComponent(route.waypoint)}&travelmode=walking');
  }

  @override
  Future<bool> openRoute(
      {required LocationState location, required RouteSuggestion route}) {
    return launchUrl(buildRouteUri(location: location, route: route),
        mode: LaunchMode.externalApplication);
  }
}
