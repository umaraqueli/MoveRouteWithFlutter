enum ActivityMode { caminhada, corrida, bicicleta }

enum RoutePreference { parques, poucoTransito, iluminado, circuito }

class ExploreEstimates {
  const ExploreEstimates({
    required this.durationMinutes,
    required this.pace,
    required this.elevationGain,
    required this.calories,
  });

  final int durationMinutes;
  final String pace;
  final int elevationGain;
  final int calories;
}
