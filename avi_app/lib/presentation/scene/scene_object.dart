import 'package:material_ui/material_ui.dart';

import 'tri_mesh.dart';

/// Eigene Bewegungsparameter eines Objekts (jedes Objekt dreht sich um seinen eigenen Schwerpunkt).
class ObjectMotion {
  const ObjectMotion({required this.driftPhaseX, required this.driftPhaseY});

  final double driftPhaseX;
  final double driftPhaseY;
}

/// Ein Körper der Szene: eigenes Mesh um den eigenen Schwerpunkt (Ursprung), eigener Ankerpunkt.
class SceneObject {
  SceneObject({
    required this.mesh,
    required this.anchorX,
    required this.anchorY,
    required this.radius,
    required this.motion,
    required this.neutral,
    TriMesh? round,
    // ignore: prefer_initializing_formals
  }) : _round = round;

  /// Ausgangsform (z. B. der exakte Stern).
  final TriMesh mesh;
  final TriMesh? _round;

  /// Mittelpunkt als Anteil der halben Breite/Höhe (-1..1).
  final double anchorX;
  final double anchorY;

  /// Objektradius als Anteil der kürzeren Seite.
  final double radius;
  final ObjectMotion motion;

  /// Farbe, in die das Objekt beim Verrunden übergeht.
  final Color neutral;

  /// Mittlerer Abstand der Ecken: Radius der Kugelform.
  late final double sphereRadius = mesh.meanRadius;

  /// Zweite Konfiguration derselben Ecken: gleichmäßig auf der Kugel verteilt (relaxiert).
  /// Das Objekt wandert Ecke für Ecke von [mesh] nach [roundMesh].
  /// Dieselben Ecken auf demselben Strahl, aber auf der Kugel: Zwischenziel, auf das die Spitzen fallen.
  late final TriMesh radialMesh = mesh.projectedToSphere(sphereRadius);

  late final TriMesh roundMesh = _round ?? mesh.projectedToSphere(sphereRadius);
}
