import '../entities/design.dart';
import '../entities/params.dart';
import '../entities/telemetry.dart';

/// Port zum Backend. Die Implementierung lebt in `data/`.
abstract interface class SimulationGateway {
  Future<List<Design>> listDesigns();

  /// Startet eine Simulation; Abbruch durch Abbestellen des Streams.
  Stream<Telemetry> run(String designId, Stream<Params> params);
}
