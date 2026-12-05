class StravaActivity {
  const StravaActivity(
      {required this.id,
      required this.name,
      required this.type,
      required this.startedAt,
      required this.distanceMeters,
      required this.movingTimeSeconds,
      required this.averageSpeedMps});
  final String id;
  final String name;
  final String type;
  final DateTime startedAt;
  final double distanceMeters;
  final int movingTimeSeconds;
  final double averageSpeedMps;

  double get distanceKm => distanceMeters / 1000;
  double get paceMinutesPerKm =>
      averageSpeedMps <= 0 ? 0 : 1000 / averageSpeedMps / 60;
}
