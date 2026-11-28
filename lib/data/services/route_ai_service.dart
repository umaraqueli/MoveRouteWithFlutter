import '../../domain/models/route_request.dart';
import '../../domain/models/route_suggestion.dart';

abstract interface class RouteAiService {
  Future<RouteSuggestion> generateRoute(RouteRequest request);
}

/// Implementação local temporária. A integração de produção deve ficar em um
/// backend seguro e nunca expor credenciais de IA no aplicativo.
class DemoRouteAiService implements RouteAiService {
  @override
  Future<RouteSuggestion> generateRoute(RouteRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return RouteSuggestion(
      description:
          'Circuito recreativo próximo ao ponto de partida, pensado para sua modalidade e distância escolhidas.',
      waypoint: 'Ponto de retorno estimado a ${request.distanceKm / 2} km',
      distanceKm: request.distanceKm,
      durationMinutes: (request.distanceKm * 12).round(),
      notes: const ['Sugestão gerada por IA', 'Percurso de ida e volta'],
      limitations: const [
        'Não validado para segurança ou condições reais das vias.'
      ],
    );
  }
}
