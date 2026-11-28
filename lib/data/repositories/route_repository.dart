import '../../domain/models/route_request.dart';
import '../../domain/models/route_suggestion.dart';
import '../services/route_ai_service.dart';

class RouteRepositoryException implements Exception {
  const RouteRepositoryException(this.message);
  final String message;
  @override
  String toString() => message;
}

class RouteRepository {
  RouteRepository({required RouteAiService service}) : _service = service;
  final RouteAiService _service;

  Future<RouteSuggestion> generate(RouteRequest request) async {
    final suggestion = await _service.generateRoute(request);
    if (suggestion.description.trim().isEmpty ||
        suggestion.waypoint.trim().isEmpty) {
      throw const RouteRepositoryException(
          'A resposta não trouxe uma descrição ou ponto intermediário utilizável.');
    }
    if (suggestion.distanceKm <= 0 || suggestion.durationMinutes <= 0) {
      throw const RouteRepositoryException(
          'A resposta trouxe métricas inválidas.');
    }
    if (suggestion.limitations.isEmpty) {
      throw const RouteRepositoryException(
          'A resposta não informou suas limitações.');
    }
    return suggestion;
  }
}
