import 'package:dio/dio.dart';

import '../../domain/models/route_request.dart';
import '../../domain/models/route_suggestion.dart';
import 'gemini_route_ai_service.dart' show RouteAiException;
import 'route_ai_service.dart';

class GatewayRouteAiService implements RouteAiService {
  GatewayRouteAiService({required this.baseUrl, Dio? client})
      : _client = client ?? Dio();

  final String baseUrl;
  final Dio _client;

  @override
  Future<RouteSuggestion> generateRoute(RouteRequest request) async {
    final Response<Map<String, dynamic>> response;
    try {
      response = await _client.post<Map<String, dynamic>>(
        '$baseUrl/api/routes',
        data: {
          'activity': request.activity.name,
          'distanceKm': request.distanceKm,
          'preferences': request.preferences.map((item) => item.name).toList(),
          'latitude': request.latitude,
          'longitude': request.longitude,
          'manualAddress': request.manualAddress,
        },
      );
    } on DioException catch (error) {
      throw RouteAiException(_errorMessage(error));
    }
    final data = response.data;
    if (data == null) {
      throw const RouteAiException('Gateway retornou uma resposta vazia.');
    }
    return RouteSuggestion(
      description: data['description'] as String? ?? '',
      waypoint: data['waypoint'] as String? ?? '',
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 0,
      notes: _strings(data['notes']),
      limitations: _strings(data['limitations']),
    );
  }

  /// Usa a mensagem `error` do gateway (ex.: Codex não logado, tempo esgotado).
  String _errorMessage(DioException error) {
    final body = error.response?.data;
    if (body is Map && body['error'] is String) {
      return body['error'] as String;
    }
    final status = error.response?.statusCode;
    return status == null
        ? 'Não foi possível conectar ao gateway em $baseUrl.'
        : 'Falha no gateway de rotas ($status).';
  }

  List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}
