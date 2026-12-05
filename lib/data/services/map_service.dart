import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/explore_preferences.dart';
import '../../domain/models/location_state.dart';
import '../../domain/models/route_suggestion.dart';

abstract interface class MapService {
  Uri buildRouteUri(
      {required LocationState location,
      required RouteSuggestion route,
      ActivityMode activity});
  Future<bool> openRoute(
      {required LocationState location,
      required RouteSuggestion route,
      ActivityMode activity});
}

class GoogleMapsService implements MapService {
  /// Percurso de ida e volta: origem → ponto de retorno → origem, para o mapa
  /// mostrar a distância total (e não só a ida).
  @override
  Uri buildRouteUri(
      {required LocationState location,
      required RouteSuggestion route,
      ActivityMode activity = ActivityMode.corrida}) {
    final origin = location.latitude != null && location.longitude != null
        ? '${location.latitude},${location.longitude}'
        : location.address ?? 'Minha localização';
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'origin': origin,
      'destination': origin,
      'waypoints': route.waypoint,
      'travelmode':
          activity == ActivityMode.bicicleta ? 'bicycling' : 'walking',
    });
  }

  @override
  Future<bool> openRoute(
      {required LocationState location,
      required RouteSuggestion route,
      ActivityMode activity = ActivityMode.corrida}) {
    return launchUrl(
        buildRouteUri(location: location, route: route, activity: activity),
        mode: LaunchMode.externalApplication);
  }
}
