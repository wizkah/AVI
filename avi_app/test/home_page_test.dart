import 'package:avi_app/domain/entities/design.dart';
import 'package:avi_app/domain/entities/params.dart';
import 'package:avi_app/domain/entities/telemetry.dart';
import 'package:avi_app/domain/gateways/simulation_gateway.dart';
import 'package:avi_app/domain/usecases/list_designs.dart';
import 'package:avi_app/domain/usecases/run_simulation.dart';
import 'package:avi_app/main.dart';
import 'package:avi_app/presentation/avi_view_model.dart';
import 'package:avi_app/presentation/scene/scene_painter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Gateway implements SimulationGateway {
  @override
  Future<List<Design>> listDesigns() async => const [
    Design(
      id: 'hildegard-orgon',
      name: 'Alpha',
      tagline: 'tag',
      lore: 'lore',
      layers: [
        Layer(material: 'x', kind: MaterialKind.organic, thicknessMm: 10),
        Layer(material: 'y', kind: MaterialKind.metallic, thicknessMm: 5),
      ],
    ),
    Design(
      id: 'gouda-pyramide',
      name: 'Beta',
      tagline: '',
      lore: '',
      layers: [],
    ),
  ];

  @override
  Stream<Telemetry> run(String designId, Stream<Params> params) async* {
    await params.first;
    yield* Stream.periodic(
      const Duration(milliseconds: 50),
      (i) => Telemetry(
        tMs: i * 50,
        orgonFlux: 40,
        vrilResonance: 50,
        schwurbelIndex: 60,
        auraGlow: 0.5,
        verdict: 'Urteil $designId',
      ),
    );
  }
}

void main() {
  testWidgets('HomePage rendert ohne Exception und wechselt Design', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final g = _Gateway();
    final vm = AviViewModel(ListDesigns(g), RunSimulation(g));
    // Echte Zeit: die Streams laufen mit echten Timern.
    await tester.runAsync(vm.init);
    await tester.pumpWidget(AviApp(viewModel: vm));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    // Start: nur die Figur.
    final figure = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is ScenePainter,
    );
    expect(figure, findsOneWidget);
    expect(find.byType(Text), findsNothing);

    Future<void> settle() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> choose(Finder openOn, String label) async {
      await tester.tap(openOn);
      await settle();
      await tester.tap(find.text(label).last);
      await settle();
      expect(tester.takeException(), isNull);
    }

    await tester.drag(figure, const Offset(80, 40));
    await choose(figure, 'Gouda-Pyramide');
    await choose(figure, 'Vril-Analysenator');
    expect(find.text('Urteil gouda-pyramide'), findsOneWidget);

    await choose(find.text('Beta'), 'Hildegard-Sterne');
    await choose(figure, 'Vril-Analysenator');
    expect(find.text('Urteil hildegard-orgon'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    vm.dispose();
  });
}
