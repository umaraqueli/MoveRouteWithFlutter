import 'dart:convert';

import 'package:dio/dio.dart';

import '../../domain/models/route_request.dart';
import '../../domain/models/route_suggestion.dart';
import 'route_ai_service.dart';

class GeminiRouteAiService implements RouteAiService {
  GeminiRouteAiService(
      {required String apiKey,
      this.model = 'gemini-3.5-flash-lite',
      Dio? client})
      : _apiKey = apiKey,
        _client = client ?? Dio();

  final String _apiKey;
  final String model;
  final Dio _client;

  @override
  Future<RouteSuggestion> generateRoute(RouteRequest request) async {
    if (_apiKey.trim().isEmpty) {
      throw const RouteAiException('Chave do Gemini não configurada.');
    }
    final origin = request.latitude != null && request.longitude != null
        ? '${request.latitude},${request.longitude}'
        : request.manualAddress ?? 'ponto de partida informado pelo usuário';
    final response = await _client.post<Map<String, dynamic>>(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
      queryParameters: {'key': _apiKey},
      data: {
        'system_instruction': {
          'parts': [
            {
              'text':
                  'Você sugere percursos recreativos. Nunca afirme que uma rota é segura, validada ou adequada às condições reais das vias.'
            }
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': _prompt(request, origin)}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.2,
          'responseMimeType': 'application/json',
          'responseSchema': {
            'type': 'OBJECT',
            'properties': {
              'description': {'type': 'STRING'},
              'waypoint': {'type': 'STRING'},
              'distanceKm': {'type': 'NUMBER'},
              'durationMinutes': {'type': 'INTEGER'},
              'notes': {
                'type': 'ARRAY',
                'items': {'type': 'STRING'}
              },
              'limitations': {
                'type': 'ARRAY',
                'items': {'type': 'STRING'}
              },
            },
            'required': [
              'description',
              'waypoint',
              'distanceKm',
              'durationMinutes',
              'notes',
              'limitations'
            ],
          },
        },
      },
      options: Options(headers: {'x-goog-api-key': _apiKey}),
    );
    try {
      final text = response.data?['candidates']?[0]?['content']?['parts']?[0]
          ?['text'] as String?;
      if (text == null || text.trim().isEmpty) {
        throw const RouteAiException('O Gemini não retornou conteúdo.');
      }
      final json = _decodeJson(text);
      return RouteSuggestion(
        description: _string(json['description']),
        waypoint: _string(json['waypoint']),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        durationMinutes: (json['durationMinutes'] as num).toInt(),
        notes: _strings(json['notes']),
        limitations: _strings(json['limitations']),
      );
    } on DioException catch (error) {
      throw RouteAiException(
          'Falha na comunicação com o Gemini (${error.response?.statusCode ?? 'rede'}).');
    } catch (error) {
      if (error is RouteAiException) {
        rethrow;
      }
      throw const RouteAiException(
          'Resposta do Gemini fora do formato esperado.');
    }
  }

  String _prompt(RouteRequest request, String origin) =>
      'Crie uma sugestão de rota de ida e volta em português. Origem: $origin. Modalidade: ${request.activity.name}. Distância total aproximada: ${request.distanceKm} km. Preferências: ${request.preferences.map((item) => item.name).join(', ')}. O waypoint deve ser um ponto de referência textual utilizável no Google Maps. Retorne somente JSON no formato solicitado. A rota é apenas uma sugestão.';

  Map<String, dynamic> _decodeJson(String value) {
    final start = value.indexOf('{');
    final end = value.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw const RouteAiException('JSON ausente na resposta do Gemini.');
    }
    return Map<String, dynamic>.from(
        jsonDecode(value.substring(start, end + 1)) as Map);
  }

  String _string(Object? value) => value is String ? value.trim() : '';
  List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}

class RouteAiException implements Exception {
  const RouteAiException(this.message);
  final String message;
  @override
  String toString() => message;
}
