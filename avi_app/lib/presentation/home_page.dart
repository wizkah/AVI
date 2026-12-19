import 'package:material_ui/material_ui.dart';

import '../domain/entities/design.dart';
import '../domain/entities/params.dart';
import '../domain/entities/telemetry.dart';
import 'avi_view_model.dart';
import 'display.dart';
import 'display_menu.dart';
import 'scene/animated_scene.dart';
import 'widgets/layer_stack_painter.dart';
import 'widgets/param_slider.dart';
import 'widgets/sparkline.dart';

/// Zeigt nur die gewählte Darstellung; Antippen öffnet die Auswahl.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: StreamBuilder<Display>(
      stream: viewModel.display$,
      initialData: const ImageDisplay('hildegard-orgon'),
      builder: (context, snap) => switch (snap.data!) {
        ImageDisplay(:final shapeId) => _Figure(
          viewModel: viewModel,
          shapeId: shapeId,
        ),
        AnalysenatorDisplay() => _AnalysenatorPage(viewModel: viewModel),
      },
    ),
  );
}

class _Figure extends StatelessWidget {
  const _Figure({required this.viewModel, required this.shapeId});
  final AviViewModel viewModel;
  final String shapeId;

  @override
  Widget build(BuildContext context) => StreamBuilder<Telemetry>(
    stream: viewModel.telemetry$,
    builder: (context, t) => AnimatedScene(
      shapeId: shapeId,
      glow: t.data?.auraGlow ?? 0,
      onTap: (position) => showDisplayMenu(context, position, viewModel),
    ),
  );
}

/// Messwerte samt Reglern; Antippen neben die Regler öffnet die Auswahl.
class _AnalysenatorPage extends StatelessWidget {
  const _AnalysenatorPage({required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapUp: (d) => showDisplayMenu(context, d.globalPosition, viewModel),
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DesignInfo(viewModel: viewModel),
          _Analysenator(viewModel: viewModel),
          _Controls(viewModel: viewModel),
        ],
      ),
    ),
  );
}

/// Untertitel und Legende der gewählten Bauweise (gewählt wird über die Darstellung).
class _DesignInfo extends StatelessWidget {
  const _DesignInfo({required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => StreamBuilder<Design>(
    stream: viewModel.selected$,
    builder: (context, snap) {
      final selected = snap.data;
      if (selected == null) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(selected.name, style: Theme.of(context).textTheme.titleLarge),
          Text(
            selected.tagline,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(selected.lore),
          const SizedBox(height: 12),
        ],
      );
    },
  );
}

class _Analysenator extends StatelessWidget {
  const _Analysenator({required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vril-Analysenator',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _CrossSection(viewModel: viewModel),
          const SizedBox(height: 8),
          _Readings(viewModel: viewModel),
        ],
      ),
    ),
  );
}

class _CrossSection extends StatelessWidget {
  const _CrossSection({required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => StreamBuilder<Design>(
    stream: viewModel.selected$,
    builder: (context, snap) => snap.hasData
        ? SizedBox(
            height: 150,
            width: double.infinity,
            child: CustomPaint(painter: LayerStackPainter(design: snap.data!)),
          )
        : const SizedBox.shrink(),
  );
}

class _Readings extends StatelessWidget {
  const _Readings({required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => StreamBuilder<Telemetry>(
    stream: viewModel.telemetry$,
    builder: (context, snap) {
      final t = snap.data;
      if (t == null) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Gauge('Orgon-Fluss', t.orgonFlux),
          _Gauge('Vril-Resonanz', t.vrilResonance),
          _Gauge('Schwurbel-Index', t.schwurbelIndex),
          const SizedBox(height: 8),
          StreamBuilder<List<double>>(
            stream: viewModel.history$,
            builder: (_, h) => Sparkline(values: h.data ?? const []),
          ),
          const SizedBox(height: 8),
          Text(t.verdict, style: Theme.of(context).textTheme.titleMedium),
        ],
      );
    },
  );
}

class _Gauge extends StatelessWidget {
  const _Gauge(this.label, this.value);
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        SizedBox(width: 130, child: Text(label)),
        Expanded(child: LinearProgressIndicator(value: value / 100)),
        SizedBox(
          width: 48,
          child: Text(value.toStringAsFixed(0), textAlign: TextAlign.end),
        ),
      ],
    ),
  );
}

class _Controls extends StatelessWidget {
  const _Controls({required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => StreamBuilder<Params>(
    stream: viewModel.params$,
    builder: (context, snap) {
      final p = snap.data ?? Params.initial;
      return Column(
        children: [
          ParamSlider(
            label: 'Mondphase',
            value: p.moonPhase,
            onChanged: (v) =>
                viewModel.updateParams((x) => x.copyWith(moonPhase: v)),
          ),
          ParamSlider(
            label: 'Intention',
            value: p.intention,
            onChanged: (v) =>
                viewModel.updateParams((x) => x.copyWith(intention: v)),
          ),
          ParamSlider(
            label: 'Skeptiker im Raum',
            value: p.skeptic,
            onChanged: (v) =>
                viewModel.updateParams((x) => x.copyWith(skeptic: v)),
          ),
          ParamSlider(
            label: 'WLAN-Smog',
            value: p.wifi,
            onChanged: (v) =>
                viewModel.updateParams((x) => x.copyWith(wifi: v)),
          ),
        ],
      );
    },
  );
}
