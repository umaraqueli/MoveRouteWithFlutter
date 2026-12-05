import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../domain/models/strava_activity.dart';
import '../../../../data/services/strava_service.dart';

class ActivityEvolutionView extends StatefulWidget {
  const ActivityEvolutionView({super.key});

  @override
  State<ActivityEvolutionView> createState() => _ActivityEvolutionViewState();
}

class _ActivityEvolutionViewState extends State<ActivityEvolutionView> {
  late final StravaConfig _config;
  late final StravaService _service;
  String? _message;
  bool _syncing = false;
  List<StravaActivity> _activities = const [];

  @override
  void initState() {
    super.initState();
    _config = const StravaConfig(
      clientId: String.fromEnvironment('STRAVA_CLIENT_ID'),
      clientSecret: String.fromEnvironment('STRAVA_CLIENT_SECRET'),
      redirectUri: String.fromEnvironment('STRAVA_REDIRECT_URI',
          defaultValue: 'http://localhost:8080/oauth/strava/callback'),
    );
    _service = StravaService(config: _config);
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleCallback());
  }

  Future<void> _handleCallback() async {
    final code = Uri.base.queryParameters['code'];
    if (code == null || code.isEmpty || !_config.isConfigured) return;
    setState(() {
      _syncing = true;
      _message = 'Conectando ao Strava...';
    });
    try {
      final token = await _service.exchangeCode(code);
      final activities = await _service.fetchActivities(token);
      if (!mounted) return;
      setState(() {
        _activities = activities;
        _syncing = false;
        _message =
            'Strava conectado. ${activities.length} atividades importadas.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _syncing = false;
        _message = 'Não foi possível sincronizar o Strava. Tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasStravaData = _activities.isNotEmpty;
    final distance = hasStravaData
        ? _activities.fold<double>(0, (sum, item) => sum + item.distanceKm)
        : 24.8;
    final movingSeconds = hasStravaData
        ? _activities.fold<int>(0, (sum, item) => sum + item.movingTimeSeconds)
        : 9960;
    final pace = hasStravaData ? _averagePace(_activities) : 6.7;
    final chartValues = hasStravaData
        ? _activities.reversed
            .take(7)
            .map((item) => item.paceMinutesPerKm)
            .where((item) => item > 0)
            .toList()
        : <double>[];
    final runningActivities = _activities
        .where((item) => item.type.toLowerCase() == 'run')
        .toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final bestRun = runningActivities.isNotEmpty
        ? runningActivities
            .reduce((a, b) => a.paceMinutesPerKm <= b.paceMinutesPerKm ? a : b)
        : null;
    final slowestRun = runningActivities.isNotEmpty
        ? runningActivities
            .reduce((a, b) => a.paceMinutesPerKm >= b.paceMinutesPerKm ? a : b)
        : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('Sua evolução',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const Spacer(),
          IconButton(
              tooltip: 'Filtrar período',
              onPressed: () {},
              icon: const Icon(Icons.tune)),
        ]),
        const SizedBox(height: 8),
        Text('Acompanhe tempo, ritmo e consistência ao longo das semanas.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant, height: 1.4)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: colors.tertiary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.tertiary.withOpacity(0.32))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.insights_outlined, color: colors.tertiary),
            const SizedBox(width: 12),
            Expanded(
                child: Text(
                    _message ??
                        'Dados de demonstração. Conecte o Strava para acompanhar sua evolução real.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: colors.onSurface, height: 1.4))),
          ]),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () async {
            if (!_config.isConfigured || _syncing) return;
            await launchUrl(_service.authorizationUri(),
                mode: LaunchMode.externalApplication);
          },
          icon: _syncing
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.sync),
          label: Text(_config.isConfigured
              ? 'Conectar ao Strava'
              : 'Configure o Strava para conectar'),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
              child: _MetricCard(
                  label: 'Distância',
                  value: '${_formatDecimal(distance)} km',
                  caption:
                      hasStravaData ? 'importado do Strava' : '+12% no mês',
                  icon: Icons.route,
                  color: colors.secondary)),
          const SizedBox(width: 12),
          Expanded(
              child: _MetricCard(
                  label: 'Tempo ativo',
                  value: _formatDuration(movingSeconds),
                  caption:
                      hasStravaData ? 'importado do Strava' : '+18% no mês',
                  icon: Icons.timer_outlined,
                  color: colors.primary)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: _MetricCard(
                  label: 'Ritmo médio',
                  value: '${_formatPace(pace)} /km',
                  caption: hasStravaData
                      ? 'média das atividades'
                      : '-8% mais rápido',
                  icon: Icons.speed,
                  color: colors.tertiary)),
          const SizedBox(width: 12),
          Expanded(
              child: _MetricCard(
                  label: 'Atividades',
                  value: '${hasStravaData ? _activities.length : 8}',
                  caption: hasStravaData ? 'sincronizadas' : 'neste mês',
                  icon: Icons.local_fire_department_outlined,
                  color: colors.secondary)),
        ]),
        const SizedBox(height: 28),
        _ComparisonCard(
          best: bestRun,
          slowest: slowestRun,
          colors: colors,
        ),
        const SizedBox(height: 28),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Ritmo ao longo do tempo',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          Text('4 semanas',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: colors.onSurfaceVariant)),
        ]),
        const SizedBox(height: 12),
        Container(
          height: 230,
          padding: const EdgeInsets.fromLTRB(12, 18, 18, 12),
          decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24)),
          child: CustomPaint(
              painter: _EvolutionChartPainter(colors, chartValues),
              child: const SizedBox.expand()),
        ),
        const SizedBox(height: 24),
        Text('Atividades recentes',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (hasStravaData)
          ..._activities.take(5).map((activity) => _ActivityRow(
                title: activity.name,
                subtitle:
                    '${_formatDate(activity.startedAt)} • ${_formatDecimal(activity.distanceKm)} km • ${_formatDuration(activity.movingTimeSeconds)}',
                icon: _iconForType(activity.type),
              ))
        else ...const [
          _ActivityRow(
              title: 'Corrida matinal',
              subtitle: 'Hoje • 5,2 km • 34 min',
              icon: Icons.directions_run),
          _ActivityRow(
              title: 'Caminhada no parque',
              subtitle: 'Terça • 3,8 km • 46 min',
              icon: Icons.directions_walk),
          _ActivityRow(
              title: 'Pedal de fim de semana',
              subtitle: 'Domingo • 15,8 km • 52 min',
              icon: Icons.directions_bike),
        ],
      ]),
    );
  }

  double _averagePace(List<StravaActivity> activities) {
    final valid = activities.where((item) => item.paceMinutesPerKm > 0);
    if (valid.isEmpty) return 0;
    return valid.fold<double>(0, (sum, item) => sum + item.paceMinutesPerKm) /
        valid.length;
  }
}

String _formatDecimal(double value) =>
    value.toStringAsFixed(1).replaceAll('.', ',');

String _formatDuration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  return hours > 0 ? '${hours}h ${minutes}min' : '${minutes}min';
}

String _formatPace(double pace) {
  final minutes = pace.floor();
  final seconds = ((pace - minutes) * 60).round().clamp(0, 59);
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';

IconData _iconForType(String type) {
  switch (type.toLowerCase()) {
    case 'run':
      return Icons.directions_run;
    case 'walk':
      return Icons.directions_walk;
    case 'ride':
      return Icons.directions_bike;
    default:
      return Icons.fitness_center;
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard(
      {required this.best, required this.slowest, required this.colors});

  final StravaActivity? best;
  final StravaActivity? slowest;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final hasRealData = best != null && slowest != null;
    final bestPace = best?.paceMinutesPerKm ?? 6.7;
    final slowestPace = slowest?.paceMinutesPerKm ?? 7.4;
    final improvement = slowestPace <= 0
        ? 0.0
        : ((slowestPace - bestPace) / slowestPace * 100).roundToDouble();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.secondary.withOpacity(0.18),
            colors.primary.withOpacity(0.10)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.secondary.withOpacity(0.24)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.compare_arrows, color: colors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Melhor e menor tempo',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
          if (improvement > 0)
            Text('-${improvement.toInt()}%',
                style: TextStyle(
                    color: colors.primary, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 6),
        Text(
            hasRealData
                ? 'Melhor ritmo x ritmo mais lento'
                : 'Exemplo de comparação',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: _ComparisonColumn(
            label: 'Melhor ritmo',
            date: best == null ? 'Melhor marca' : _formatDate(best!.startedAt),
            pace: _formatPace(bestPace),
            time: best == null
                ? '34 min'
                : _formatDuration(best!.movingTimeSeconds),
            distance: best == null
                ? '5,2 km'
                : '${_formatDecimal(best!.distanceKm)} km',
            color: colors.primary,
          )),
          Container(
              width: 1, height: 64, color: colors.onSurface.withOpacity(0.12)),
          Expanded(
              child: _ComparisonColumn(
            label: 'Maior tempo',
            date: slowest == null
                ? 'Menor marca'
                : _formatDate(slowest!.startedAt),
            pace: _formatPace(slowestPace),
            time: slowest == null
                ? '46 min'
                : _formatDuration(slowest!.movingTimeSeconds),
            distance: slowest == null
                ? '4,2 km'
                : '${_formatDecimal(slowest!.distanceKm)} km',
            color: colors.tertiary,
          )),
        ]),
      ]),
    );
  }
}

class _ComparisonColumn extends StatelessWidget {
  const _ComparisonColumn(
      {required this.label,
      required this.date,
      required this.pace,
      required this.time,
      required this.distance,
      required this.color});
  final String label;
  final String date;
  final String pace;
  final String time;
  final String distance;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(date, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 8),
          Text('$pace /km',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          Text('$time • $distance',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.label,
      required this.value,
      required this.caption,
      required this.icon,
      required this.color});
  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 12),
          Text(label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(caption,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: color)),
        ]),
      );
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow(
      {required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 2),
        leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            child: Icon(icon, color: Theme.of(context).colorScheme.secondary)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      );
}

class _EvolutionChartPainter extends CustomPainter {
  const _EvolutionChartPainter(this.colors, this.values);
  final ColorScheme colors;
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = colors.onSurface.withOpacity(0.08)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final line = Paint()
      ..color = colors.secondary
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final points = values.isEmpty
        ? [0.72, 0.62, 0.67, 0.48, 0.42, 0.35, 0.28]
        : _normalize(values);
    final path = Path()..moveTo(0, size.height * points.first);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(
          size.width * i / (points.length - 1), size.height * points[i]);
    }
    canvas.drawPath(path, line);
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(
          Offset(size.width * i / (points.length - 1), size.height * points[i]),
          5,
          Paint()..color = colors.secondary);
    }
  }

  @override
  bool shouldRepaint(covariant _EvolutionChartPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.values != values;

  List<double> _normalize(List<double> source) {
    if (source.length == 1) return [0.5, 0.5];
    final min = source.reduce((a, b) => a < b ? a : b);
    final max = source.reduce((a, b) => a > b ? a : b);
    final range = max - min;
    return source
        .map((value) => range == 0 ? 0.5 : 0.18 + (value - min) / range * 0.64)
        .toList();
  }
}
