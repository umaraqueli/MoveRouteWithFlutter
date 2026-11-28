import 'route_suggestion.dart';

enum RouteGenerationStatus { idle, loading, success, error }

class RouteGenerationState {
  const RouteGenerationState({
    this.status = RouteGenerationStatus.idle,
    this.suggestion,
    this.message,
  });

  final RouteGenerationStatus status;
  final RouteSuggestion? suggestion;
  final String? message;
}
