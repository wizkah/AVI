import '../entities/design.dart';
import '../gateways/simulation_gateway.dart';

class ListDesigns {
  const ListDesigns(this._gateway);
  final SimulationGateway _gateway;

  Future<List<Design>> call() => _gateway.listDesigns();
}
