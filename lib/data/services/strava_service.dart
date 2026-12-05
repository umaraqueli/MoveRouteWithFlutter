import 'package:dio/dio.dart';

import '../../domain/models/strava_activity.dart';

class StravaConfig {
  const StravaConfig(
      {required this.clientId,
      required this.clientSecret,
      required this.redirectUri});
  final String clientId;
  final String clientSecret;
  final String redirectUri;
  bool get isConfigured => clientId.isNotEmpty && clientSecret.isNotEmpty;
}

class StravaService {
  StravaService({required this.config, Dio? client})
      : _client = client ?? Dio();
  final StravaConfig config;
  final Dio _client;

  Uri authorizationUri() => Uri.https('www.strava.com', '/oauth/authorize', {
        'client_id': config.clientId,
        'response_type': 'code',
        'redirect_uri': config.redirectUri,
        'approval_prompt': 'auto',
        'scope': 'activity:read',
      });

  Future<String> exchangeCode(String code) async {
    final response = await _client.post<Map<String, dynamic>>(
        'https://www.strava.com/api/v3/oauth/token',
        data: {
          'client_id': config.clientId,
          'client_secret': config.clientSecret,
          'code': code,
          'grant_type': 'authorization_code',
        });
    final token = response.data?['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw Exception('Token do Strava não retornado.');
    }
    return token;
  }

  Future<List<StravaActivity>> fetchActivities(String accessToken) async {
    final response = await _client.get<List<dynamic>>(
        'https://www.strava.com/api/v3/athlete/activities',
        queryParameters: {'per_page': 50},
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}));
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((item) => StravaActivity(
              id: '${item['id']}',
              name: item['name'] as String? ?? 'Atividade',
              type: item['type'] as String? ?? 'Other',
              startedAt:
                  DateTime.tryParse(item['start_date'] as String? ?? '') ??
                      DateTime.fromMillisecondsSinceEpoch(0),
              distanceMeters: (item['distance'] as num? ?? 0).toDouble(),
              movingTimeSeconds: (item['moving_time'] as num? ?? 0).toInt(),
              averageSpeedMps: (item['average_speed'] as num? ?? 0).toDouble(),
            ))
        .toList();
  }
}
