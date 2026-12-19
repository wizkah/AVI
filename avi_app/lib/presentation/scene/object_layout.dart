import 'dart:ui';

import 'choreography.dart';
import 'scene_object.dart';

/// Wo ein Objekt auf der Fläche liegt: Mittelpunkt und Pixel je Mesh-Einheit.
/// Gemeinsam für Zeichnen und Treffertest.
({Offset center, double unit}) layoutOf(SceneObject o, Pose pose, Size size) =>
    (
      center: Offset(
        size.width / 2 * (1 + o.anchorX + pose.shiftX),
        size.height / 2 * (1 + o.anchorY + pose.shiftY),
      ),
      unit: size.shortestSide * o.radius * pose.scale,
    );
