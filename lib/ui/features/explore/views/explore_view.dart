import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/location_state.dart';
import '../../../../domain/models/explore_preferences.dart';
import '../view_models/explore_view_model.dart';
import '../../../../domain/models/route_generation_state.dart';
import '../../../../domain/models/route_suggestion.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final viewModel = context.watch<ExploreViewModel>();
    final location = viewModel.location;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.route, color: colors.onPrimary)),
            const SizedBox(width: 12),
            Text('MoveRoute',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700, letterSpacing: -0.4)),
            const Spacer(),
            IconButton(
                tooltip: 'Privacidade',
                onPressed: () {},
                icon: const Icon(Icons.shield_outlined)),
          ]),
          const SizedBox(height: 28),
          Text('Seu próximo percurso\ncomeça aqui.',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.04,
                  letterSpacing: -1.2)),
          const SizedBox(height: 12),
          Text(
              'Escolha um ponto de partida e descubra rotas para caminhar, correr ou pedalar.',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: colors.onSurfaceVariant, height: 1.45)),
          const SizedBox(height: 24),
          const _RoutePreview(),
          const SizedBox(height: 22),
          _LocationStatusCard(location: location),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: location.status == LocationStatus.requesting
                ? null
                : viewModel.requestLocation,
            icon: location.status == LocationStatus.requesting
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location),
            label: Text(location.status == LocationStatus.requesting
                ? 'Encontrando você...'
                : 'Usar minha localização'),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18))),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _showManualAddressDialog(context, viewModel),
            icon: const Icon(Icons.edit_location_alt_outlined),
            label: const Text('Usar endereço ou modo demo'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: colors.onSurface,
                side: BorderSide(color: colors.outlineVariant),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18))),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed:
                viewModel.generation.status == RouteGenerationStatus.loading
                    ? null
                    : viewModel.generateRoute,
            icon: viewModel.generation.status == RouteGenerationStatus.loading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome),
            label: Text(
                viewModel.generation.status == RouteGenerationStatus.loading
                    ? 'Criando sugestão...'
                    : 'Gerar sugestão de rota'),
          ),
          if (viewModel.generation.message != null) ...[
            const SizedBox(height: 10),
            Text(viewModel.generation.message!,
                style: TextStyle(color: colors.tertiary)),
          ],
          if (viewModel.generation.suggestion != null) ...[
            const SizedBox(height: 14),
            _SuggestionCard(suggestion: viewModel.generation.suggestion!),
          ],
          const SizedBox(height: 28),
          _ExploreControls(viewModel: viewModel),
          const SizedBox(height: 22),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, size: 18, color: colors.tertiary),
            const SizedBox(width: 10),
            Expanded(
                child: Text(
                    'A localização é usada somente para criar sugestões próximas. As rotas não são validadas como seguras.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant, height: 1.4))),
          ]),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.suggestion});
  final RouteSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: colors.primary.withOpacity(0.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.primary.withOpacity(0.35))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.auto_awesome, color: colors.primary, size: 18),
          const SizedBox(width: 8),
          Text('SUGESTÃO DE IA',
              style: TextStyle(
                  color: colors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1))
        ]),
        const SizedBox(height: 10),
        Text(suggestion.description,
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 12),
        Text(
            '${suggestion.distanceKm.toStringAsFixed(1)} km  •  ${suggestion.durationMinutes} min',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(suggestion.waypoint,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 12),
        Text(suggestion.limitations.first,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colors.tertiary)),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () async {
            final opened =
                await context.read<ExploreViewModel>().openGeneratedRoute();
            if (!context.mounted || opened) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Não foi possível abrir o Google Maps.')),
            );
          },
          icon: const Icon(Icons.map_outlined),
          label: const Text('Abrir no Google Maps'),
        ),
      ]),
    );
  }
}

class _ExploreControls extends StatelessWidget {
  const _ExploreControls({required this.viewModel});
  final ExploreViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final estimates = viewModel.estimates;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Como você quer se mover?',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      SegmentedButton<ActivityMode>(
        segments: const [
          ButtonSegment(
              value: ActivityMode.caminhada,
              label: Text('Caminhar'),
              icon: Icon(Icons.directions_walk)),
          ButtonSegment(
              value: ActivityMode.corrida,
              label: Text('Correr'),
              icon: Icon(Icons.directions_run)),
          ButtonSegment(
              value: ActivityMode.bicicleta,
              label: Text('Bike'),
              icon: Icon(Icons.directions_bike)),
        ],
        selected: {viewModel.activityMode},
        onSelectionChanged: (value) => viewModel.selectActivity(value.first),
        showSelectedIcon: false,
      ),
      const SizedBox(height: 24),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Distância',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        Text('${viewModel.distanceKm.toStringAsFixed(1)} km',
            style:
                TextStyle(color: colors.primary, fontWeight: FontWeight.w700)),
      ]),
      Slider(
          value: viewModel.distanceKm,
          min: 1,
          max: 20,
          divisions: 38,
          label: '${viewModel.distanceKm.toStringAsFixed(1)} km',
          onChanged: viewModel.setDistance),
      Wrap(
          spacing: 8,
          children: [1, 3, 5, 10]
              .map((value) => ChoiceChip(
                  label: Text('$value km'),
                  selected: viewModel.distanceKm == value,
                  onSelected: (_) => viewModel.setDistance(value.toDouble())))
              .toList()),
      const SizedBox(height: 20),
      Text('Preferências',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _preferenceChip(context, viewModel, RoutePreference.parques, 'Parques',
            Icons.park_outlined),
        _preferenceChip(context, viewModel, RoutePreference.poucoTransito,
            'Pouco trânsito', Icons.traffic_outlined),
        _preferenceChip(context, viewModel, RoutePreference.iluminado,
            'Bem iluminado', Icons.light_mode_outlined),
        _preferenceChip(context, viewModel, RoutePreference.circuito,
            'Circuito', Icons.sync),
      ]),
      const SizedBox(height: 20),
      Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18)),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _metric(context, Icons.schedule, '${estimates.durationMinutes} min',
                'tempo'),
            _metric(context, Icons.speed, estimates.pace, 'ritmo'),
            _metric(context, Icons.local_fire_department_outlined,
                '${estimates.calories} kcal', 'estimativa'),
          ])),
    ]);
  }

  Widget _preferenceChip(BuildContext context, ExploreViewModel vm,
          RoutePreference preference, String label, IconData icon) =>
      FilterChip(
          avatar: Icon(icon, size: 18),
          label: Text(label),
          selected: vm.preferences.contains(preference),
          onSelected: (_) => vm.togglePreference(preference));

  Widget _metric(
          BuildContext context, IconData icon, String value, String label) =>
      Column(children: [
        Icon(icon, size: 19, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(height: 6),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: Theme.of(context).textTheme.labelSmall)
      ]);
}

class _RoutePreview extends StatelessWidget {
  const _RoutePreview();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 188,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: colors.outlineVariant.withOpacity(0.35))),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _RouteMapPainter(colors))),
        Positioned(
            left: 20,
            top: 18,
            child: DecoratedBox(
              decoration: BoxDecoration(
                  color: colors.surface.withOpacity(0.88),
                  borderRadius: BorderRadius.circular(12)),
              child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text('ROTAS PERTO DE VOCÊ',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1))),
            )),
        Positioned(
            right: 18,
            bottom: 16,
            child: CircleAvatar(
                radius: 22,
                backgroundColor: colors.primary,
                child: Icon(Icons.navigation, color: colors.onPrimary))),
      ]),
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter(this.colors);
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = colors.onSurface.withOpacity(0.055)
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width + size.height; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), grid);
    }
    final route = Paint()
      ..color = colors.secondary
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * .16, size.height * .72)
      ..cubicTo(size.width * .28, size.height * .22, size.width * .38,
          size.height * .88, size.width * .55, size.height * .52)
      ..cubicTo(size.width * .68, size.height * .18, size.width * .74,
          size.height * .82, size.width * .88, size.height * .27);
    canvas.drawPath(path, route);
    canvas.drawCircle(Offset(size.width * .16, size.height * .72), 9,
        Paint()..color = colors.primary);
    canvas.drawCircle(Offset(size.width * .88, size.height * .27), 9,
        Paint()..color = colors.tertiary);
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class _LocationStatusCard extends StatelessWidget {
  const _LocationStatusCard({required this.location});
  final LocationState location;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final active = location.status == LocationStatus.granted ||
        location.status == LocationStatus.manual ||
        location.status == LocationStatus.demo;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Icon(active ? Icons.check_circle : Icons.location_on_outlined,
            color: active ? colors.primary : colors.secondary),
        const SizedBox(width: 12),
        Expanded(
            child: Text(
                active
                    ? location.address ?? 'Localização atual definida'
                    : 'Defina seu ponto de partida',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600))),
        if (active) Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
      ]),
    );
  }
}

Future<void> _showManualAddressDialog(
    BuildContext context, ExploreViewModel viewModel) async {
  final controller = TextEditingController();
  final address = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Defina um ponto de partida'),
      content: TextField(
          controller: controller,
          autofocus: true,
          decoration:
              const InputDecoration(hintText: 'Ex.: Av. Paulista, São Paulo')),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Usar endereço')),
        TextButton(
            onPressed: () => Navigator.pop(context, '__demo__'),
            child: const Text('Usar modo demo')),
      ],
    ),
  );
  controller.dispose();
  if (!context.mounted || address == null) return;
  if (address == '__demo__') {
    viewModel.useDemoMode();
  } else {
    viewModel.useManualAddress(address);
  }
}
