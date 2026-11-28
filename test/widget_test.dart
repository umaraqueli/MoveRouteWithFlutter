import 'package:flutter_test/flutter_test.dart';
import 'package:move_route/data/services/location_service.dart';
import 'package:move_route/domain/models/location_state.dart';
import 'package:move_route/main.dart';

class _FakeLocationService implements LocationService {
  @override
  Future<LocationState> requestCurrentLocation() async => const LocationState(
        status: LocationStatus.granted,
        latitude: -23.5617,
        longitude: -46.656,
      );
}

void main() {
  testWidgets('exibe o shell principal', (tester) async {
    await tester.pumpWidget(const MoveRouteApp());
    expect(find.text('Seu próximo percurso\ncomeça aqui.'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
  });

  test('o serviço fake permite testar localização concedida', () async {
    final state = await _FakeLocationService().requestCurrentLocation();
    expect(state.status, LocationStatus.granted);
    expect(state.hasLocation, isTrue);
  });
}
