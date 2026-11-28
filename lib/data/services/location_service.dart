import 'package:geolocator/geolocator.dart';

import '../../domain/models/location_state.dart';

abstract interface class LocationService {
  Future<LocationState> requestCurrentLocation();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationState> requestCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationState(
        status: LocationStatus.unavailable,
        message: 'Ative o serviço de localização para continuar.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationState(
        status: LocationStatus.denied,
        message: 'A permissão de localização foi negada.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationState(
        status: LocationStatus.denied,
        message:
            'A permissão foi negada. Altere-a nas configurações do dispositivo.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition();
      return LocationState(
        status: LocationStatus.granted,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return const LocationState(
        status: LocationStatus.error,
        message: 'Não foi possível obter sua localização agora.',
      );
    }
  }
}
