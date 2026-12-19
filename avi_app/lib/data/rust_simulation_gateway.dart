import 'dart:math';

import '../domain/entities/design.dart';
import '../domain/entities/params.dart';
import '../domain/entities/telemetry.dart';
import '../domain/gateways/simulation_gateway.dart';
import '../src/rust/api/avi.dart' as rust;

/// Adapter: übersetzt zwischen Rust-DTOs und Domain-Entitäten.
class RustSimulationGateway implements SimulationGateway {
  RustSimulationGateway({this.tick = const Duration(milliseconds: 100)});

  final Duration tick;

  @override
  Future<List<Design>> listDesigns() async =>
      (await rust.listDesigns()).map(_toDesign).toList();

  @override
  Stream<Telemetry> run(String designId, Stream<Params> params) async* {
    final handle = await rust.SimulationHandle.start(
      designId: designId,
      params: _toDto(await params.first),
      seed: BigInt.from(Random().nextInt(1 << 31) + 1),
    );
    final sub = params.listen((p) => handle.setParams(params: _toDto(p)));
    try {
      yield* Stream.periodic(tick)
          .asyncMap((_) => handle.step(dtMs: tick.inMilliseconds))
          .map(_toTelemetry);
    } finally {
      await sub.cancel();
      handle.dispose();
    }
  }

  Design _toDesign(rust.DesignDto d) => Design(
    id: d.id,
    name: d.name,
    tagline: d.tagline,
    lore: d.lore,
    layers: d.layers
        .map(
          (l) => Layer(
            material: l.material,
            kind: MaterialKind.values.byName(l.kind.name),
            thicknessMm: l.thicknessMm,
          ),
        )
        .toList(),
  );

  rust.ParamsDto _toDto(Params p) => rust.ParamsDto(
    moonPhase: p.moonPhase,
    intention: p.intention,
    skeptic: p.skeptic,
    wifi: p.wifi,
  );

  Telemetry _toTelemetry(rust.TelemetryDto t) => Telemetry(
    tMs: t.tMs.toInt(),
    orgonFlux: t.orgonFlux,
    vrilResonance: t.vrilResonance,
    schwurbelIndex: t.schwurbelIndex,
    auraGlow: t.auraGlow,
    verdict: t.verdict,
  );
}
