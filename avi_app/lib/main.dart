import 'package:material_ui/material_ui.dart';

import 'data/rust_simulation_gateway.dart';
import 'domain/usecases/list_designs.dart';
import 'domain/usecases/run_simulation.dart';
import 'presentation/avi_view_model.dart';
import 'presentation/home_page.dart';
import 'src/rust/frb_generated.dart';

/// Composition Root: einzige Stelle, die konkrete Klassen verdrahtet.
Future<void> main() async {
  await RustLib.init();
  final gateway = RustSimulationGateway();
  final viewModel = AviViewModel(ListDesigns(gateway), RunSimulation(gateway))
    ..init();
  runApp(AviApp(viewModel: viewModel));
}

class AviApp extends StatelessWidget {
  const AviApp({super.key, required this.viewModel});
  final AviViewModel viewModel;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Acroamatic Vril Impostator',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    ),
    home: HomePage(viewModel: viewModel),
  );
}
