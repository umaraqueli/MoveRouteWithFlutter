class RouteSuggestion {
  const RouteSuggestion({
    required this.description,
    required this.waypoint,
    required this.distanceKm,
    required this.durationMinutes,
    required this.notes,
    required this.limitations,
  });

  final String description;
  final String waypoint;
  final double distanceKm;
  final int durationMinutes;
  final List<String> notes;
  final List<String> limitations;
}
