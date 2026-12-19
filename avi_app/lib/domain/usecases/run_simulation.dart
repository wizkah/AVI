import '../entities/params.dart';
import '../entities/telemetry.dart';
import '../gateways/simulation_gateway.dart';

class RunSimulation {
  const RunSimulation(this._gateway);
  final SimulationGateway _gateway;

  Stream<Telemetry> call(String designId, Stream<Params> params) =>
      _gateway.run(designId, params);
}
