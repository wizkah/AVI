import 'package:material_ui/material_ui.dart';

import 'avi_view_model.dart';
import 'display.dart';
import 'scene/shapes.dart';

/// Auswahlmenü an der angetippten Stelle: eine der Abbildungen oder der Vril-Analysenator.
Future<void> showDisplayMenu(
  BuildContext context,
  Offset position,
  AviViewModel viewModel,
) async {
  final screen = MediaQuery.sizeOf(context);
  final chosen = await showMenu<Display>(
    context: context,
    position: RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      screen.width - position.dx,
      screen.height - position.dy,
    ),
    items: [
      for (final shape in shapeCatalog)
        PopupMenuItem(value: ImageDisplay(shape.id), child: Text(shape.label)),
      const PopupMenuItem(
        value: AnalysenatorDisplay(),
        child: Text('Vril-Analysenator'),
      ),
    ],
  );
  if (chosen != null) viewModel.selectDisplay(chosen);
}
