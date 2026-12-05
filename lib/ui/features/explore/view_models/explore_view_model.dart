import 'package:flutter/foundation.dart';

import '../../../../data/services/location_service.dart';
import '../../../../data/repositories/route_repository.dart';
import '../../../../data/services/map_service.dart';
import '../../../../domain/models/location_state.dart';
import '../../../../domain/models/explore_preferences.dart';
import '../../../../domain/models/route_generation_state.dart';
import '../../../../domain/models/route_request.dart';

class ExploreViewModel extends ChangeNotifier {
  ExploreViewModel(
      {required LocationService locationService,
      required RouteRepository routeRepository,
      required MapService mapService})
      : _locationService = locationService,
        _routeRepository = routeRepository,
        _mapService = mapService;

  final LocationService _locationService;
  final RouteRepository _routeRepository;
  final MapService _mapService;
  LocationState _location = const LocationState();
  ActivityMode _activityMode = ActivityMode.caminhada;
  double _distanceKm = 5;
  final Set<RoutePreference> _preferences = {};
  RouteGenerationState _generation = const RouteGenerationState();

  LocationState get location => _location;
  ActivityMode get activityMode => _activityMode;
  double get distanceKm => _distanceKm;
  Set<RoutePreference> get preferences => Set.unmodifiable(_preferences);
  RouteGenerationState get generation => _generation;

  ExploreEstimates get estimates {
    final speed = switch (_activityMode) {
      ActivityMode.caminhada => 5.0,
      ActivityMode.corrida => 9.0,
      ActivityMode.bicicleta => 18.0,
    };
    final caloriesPerKm = switch (_activityMode) {
      ActivityMode.caminhada => 55,
      ActivityMode.corrida => 75,
      ActivityMode.bicicleta => 35,
    };
    final pace = switch (_activityMode) {
      ActivityMode.caminhada => '12:00 /km',
      ActivityMode.corrida => '6:40 /km',
      ActivityMode.bicicleta => '3:20 /km',
    };
    return ExploreEstimates(
      durationMinutes: (_distanceKm / speed * 60).round(),
      pace: pace,
      elevationGain: (_distanceKm *
              (_preferences.contains(RoutePreference.poucoTransito) ? 7 : 10))
          .round(),
      calories: (_distanceKm * caloriesPerKm).round(),
    );
  }

  void selectActivity(ActivityMode mode) {
    _activityMode = mode;
    notifyListeners();
  }

  void setDistance(double distanceKm) {
    _distanceKm = distanceKm.clamp(1, 20);
    notifyListeners();
  }

  void togglePreference(RoutePreference preference) {
    if (!_preferences.add(preference)) _preferences.remove(preference);
    notifyListeners();
  }

  Future<void> generateRoute() async {
    if (_location.status == LocationStatus.idle ||
        _location.status == LocationStatus.requesting) {
      _generation = const RouteGenerationState(
          status: RouteGenerationStatus.error,
          message: 'Defina um ponto de partida antes de gerar uma rota.');
      notifyListeners();
      return;
    }
    _generation =
        const RouteGenerationState(status: RouteGenerationStatus.loading);
    notifyListeners();
    try {
      final result = await _routeRepository.generate(RouteRequest(
        activity: _activityMode,
        distanceKm: _distanceKm,
        preferences: Set.unmodifiable(_preferences),
        latitude: _location.latitude,
        longitude: _location.longitude,
        manualAddress: _location.address,
      ));
      _generation = RouteGenerationState(
          status: RouteGenerationStatus.success, suggestion: result);
    } catch (error) {
      _generation = RouteGenerationState(
          status: RouteGenerationStatus.error, message: error.toString());
    }
    notifyListeners();
  }

  Future<bool> openGeneratedRoute() async {
    final suggestion = _generation.suggestion;
    if (suggestion == null) return false;
    return _mapService.openRoute(
        location: _location, route: suggestion, activity: _activityMode);
  }

  Future<void> requestLocation() async {
    _location = const LocationState(status: LocationStatus.requesting);
    notifyListeners();
    _location = await _locationService.requestCurrentLocation();
    notifyListeners();
  }

  void useDemoMode() {
    _location = const LocationState(
      status: LocationStatus.demo,
      address: 'Modo demonstração',
      message: 'As sugestões serão simuladas e não usam sua localização real.',
    );
    notifyListeners();
  }

  void useManualAddress(String address) {
    final trimmedAddress = address.trim();
    if (trimmedAddress.isEmpty) return;
    _location = LocationState(
      status: LocationStatus.manual,
      address: trimmedAddress,
      message:
          'Endereço informado manualmente. Confirme o local antes de iniciar.',
    );
    notifyListeners();
  }
}
