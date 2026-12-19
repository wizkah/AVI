import 'package:avi_app/domain/entities/design.dart';
import 'package:avi_app/domain/entities/params.dart';
import 'package:avi_app/domain/entities/telemetry.dart';
import 'package:avi_app/domain/gateways/simulation_gateway.dart';
import 'package:avi_app/domain/usecases/list_designs.dart';
import 'package:avi_app/domain/usecases/run_simulation.dart';
import 'package:avi_app/presentation/avi_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeGateway implements SimulationGateway {
  @override
  Future<List<Design>> listDesigns() async => const [
    Design(id: 'a', name: 'A', tagline: '', lore: '', layers: []),
    Design(id: 'b', name: 'B', tagline: '', lore: '', layers: []),
  ];

  @override
  Stream<Telemetry> run(String designId, Stream<Params> params) =>
      Stream.periodic(
        const Duration(milliseconds: 5),
        (i) => Telemetry(
          tMs: i,
          orgonFlux: 0,
          vrilResonance: designId == 'a' ? 10 : 20,
          schwurbelIndex: 0,
          auraGlow: 0,
          verdict: designId,
        ),
      );
}

void main() {
  late AviViewModel vm;

  setUp(() async {
    final g = FakeGateway();
    vm = AviViewModel(ListDesigns(g), RunSimulation(g));
    await vm.init();
  });

  tearDown(() => vm.dispose());

  test('first design is selected after init', () async {
    expect((await vm.selected$.first).id, 'a');
  });

  test('switching design restarts the telemetry stream', () async {
    expect((await vm.telemetry$.first).verdict, 'a');
    vm.selectDesign('b');
    expect(
      (await vm.telemetry$.firstWhere((t) => t.verdict == 'b')).vrilResonance,
      20,
    );
  });

  test('streams support several listeners (multiple StreamBuilders)', () async {
    final a = vm.selected$.first;
    final b = vm.selected$.first;
    expect((await a).id, (await b).id);
    final t1 = vm.telemetry$.first;
    final t2 = vm.history$.first;
    await Future.wait([t1, t2]);
  });

  test('streams survive all listeners leaving and returning', () async {
    final first = await vm.telemetry$.first;
    final again = await vm.telemetry$.first;
    expect(again.verdict, first.verdict);
    expect((await vm.selected$.first).id, 'a');
    expect((await vm.selected$.first).id, 'a');
    expect((await vm.history$.first), isA<List<double>>());
  });

  test('updateParams emits changed params', () async {
    vm.updateParams((p) => p.copyWith(skeptic: 0.9));
    expect((await vm.params$.first).skeptic, 0.9);
  });
}
