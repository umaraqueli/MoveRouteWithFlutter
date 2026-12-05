import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/services/location_service.dart';
import 'data/repositories/route_repository.dart';
import 'data/services/route_ai_service.dart';
import 'data/services/gemini_route_ai_service.dart';
import 'data/services/gateway_route_ai_service.dart';
import 'data/services/map_service.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/explore/view_models/explore_view_model.dart';
import 'ui/features/shell/views/move_route_shell.dart';

void main() {
  runApp(const MoveRouteApp());
}

class MoveRouteApp extends StatelessWidget {
  const MoveRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    const geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
    const geminiModel = String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: 'gemini-3.5-flash-lite',
    );
    const gatewayUrl = String.fromEnvironment('ROUTE_GATEWAY_URL');
    return ChangeNotifierProvider(
      create: (_) => ExploreViewModel(
        locationService: GeolocatorLocationService(),
        routeRepository: RouteRepository(
          service: gatewayUrl.isNotEmpty
              ? GatewayRouteAiService(baseUrl: gatewayUrl)
              : geminiApiKey.isEmpty
                  ? DemoRouteAiService()
                  : GeminiRouteAiService(
                      apiKey: geminiApiKey,
                      model: geminiModel,
                    ),
        ),
        mapService: GoogleMapsService(),
      ),
      child: MaterialApp(
        title: 'MoveRoute',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const MoveRouteShell(),
      ),
    );
  }
}
