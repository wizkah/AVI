import 'package:avi_app/data/rust_simulation_gateway.dart';
import 'package:avi_app/src/rust/frb_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => await RustLib.init());

  testWidgets('Rust-Backend liefert vier Bauweisen', (tester) async {
    final designs = await RustSimulationGateway().listDesigns();
    expect(designs.length, 4);
    expect(designs.first.id, 'hildegard-orgon');
  });
}
