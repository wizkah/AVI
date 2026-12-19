import 'package:material_ui/material_ui.dart';

import '../../domain/entities/design.dart';

/// Querschnitt durch die Schichten eines Bretts (Teil des Vril-Analysenators).
class LayerStackPainter extends CustomPainter {
  LayerStackPainter({required this.design});

  final Design design;

  @override
  void paint(Canvas canvas, Size size) {
    final total = design.layers.fold<double>(0, (s, l) => s + l.thicknessMm);
    if (total == 0) return;
    var top = 0.0;
    for (final (i, layer) in design.layers.indexed) {
      final h = size.height * layer.thicknessMm / total;
      final rect = Rect.fromLTWH(0, top, size.width, h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(4)),
        Paint()..color = _color(layer.kind, i),
      );
      _label(canvas, rect, layer.material);
      top += h;
    }
  }

  void _label(Canvas canvas, Rect rect, String text) {
    if (rect.height < 14) return;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.black87, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width - 8);
    tp.paint(canvas, Offset(rect.left + 6, rect.center.dy - tp.height / 2));
  }

  Color _color(MaterialKind kind, int i) {
    final shift = (i % 3) * 0.06;
    return switch (kind) {
      MaterialKind.organic => HSLColor.fromAHSL(
        1,
        45 + i * 7,
        0.55,
        0.65 - shift,
      ).toColor(),
      MaterialKind.metallic => HSLColor.fromAHSL(
        1,
        210,
        0.08,
        0.65 - shift,
      ).toColor(),
      MaterialKind.mineral => HSLColor.fromAHSL(
        1,
        185,
        0.7,
        0.75 - shift,
      ).toColor(),
    };
  }

  @override
  bool shouldRepaint(LayerStackPainter old) => old.design != design;
}
