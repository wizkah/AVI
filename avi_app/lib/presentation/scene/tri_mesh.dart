import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart';

/// Ein farbiges Dreieck im Raum (z zeigt zum Betrachter).
class Tri {
  const Tri(this.a, this.b, this.c, this.color);

  final Vector3 a;
  final Vector3 b;
  final Vector3 c;
  final Color color;

  Tri transformed(Matrix4 m) =>
      Tri(m.transformed3(a), m.transformed3(b), m.transformed3(c), color);

  double get area => (b - a).cross(c - a).length / 2;
}

/// Unveränderliche Dreiecksmenge; alle Operationen liefern neue Meshes.
class TriMesh {
  const TriMesh(this.tris);

  final List<Tri> tris;

  int get length => tris.length;

  Iterable<Vector3> get vertices => tris.expand((t) => [t.a, t.b, t.c]);

  TriMesh transformed(Matrix4 m) =>
      TriMesh([for (final t in tris) t.transformed(m)]);

  /// Flächengewichteter Schwerpunkt der Oberfläche.
  Vector3 get centroid {
    final sum = Vector3.zero();
    var total = 0.0;
    for (final t in tris) {
      final w = t.area;
      sum.add(((t.a + t.b + t.c)..scale(1 / 3))..scale(w));
      total += w;
    }
    return total == 0 ? Vector3.zero() : (sum..scale(1 / total));
  }

  /// Schwerpunkt in den Ursprung, größter Abstand = 1.
  TriMesh normalized() {
    final c = centroid;
    final moved = transformed(
      Matrix4.identity()..translateByDouble(-c.x, -c.y, -c.z, 1),
    );
    final radius = moved.vertices.map((v) => v.length).reduce(max);
    final k = 1 / radius;
    return moved.transformed(Matrix4.identity()..scaleByDouble(k, k, k, 1));
  }

  /// Mittlerer Abstand der Ecken vom Ursprung (Radius der Zielkugel beim Morphen).
  double get meanRadius {
    final radii = vertices.map((v) => v.length).toList();
    return radii.reduce((a, b) => a + b) / radii.length;
  }

  /// Gleiche Topologie, alle Ecken radial auf die Kugel mit Radius [radius] gesetzt.
  /// Die Dreiecke behalten Reihenfolge und Farbe, so lässt sich Ecke für Ecke überblenden.
  TriMesh projectedToSphere(double radius) {
    Vector3 onSphere(Vector3 v) =>
        v.length < 1e-9 ? v.clone() : (v.normalized()..scale(radius));
    return TriMesh([
      for (final t in tris)
        Tri(onSphere(t.a), onSphere(t.b), onSphere(t.c), t.color),
    ]);
  }

  /// Teilt jedes Dreieck [levels]-mal in vier. Ohne [sphereRadius] bleiben die Flächen eben;
  /// mit [sphereRadius] werden die Mittelpunkte auf die Kugel gezogen (geodätisch, ergibt ähnlich
  /// große Dreiecke). Beide Varianten liefern dieselbe Topologie und Reihenfolge.
  TriMesh subdivided(int levels, {double? sphereRadius}) {
    Vector3 mid(Vector3 p, Vector3 q) {
      final m = (p + q)..scale(0.5);
      return sphereRadius == null || m.length < 1e-9
          ? m
          : (m.normalized()..scale(sphereRadius));
    }

    var tris = this.tris;
    for (var l = 0; l < levels; l++) {
      tris = [
        for (final t in tris)
          ...() {
            final ab = mid(t.a, t.b);
            final bc = mid(t.b, t.c);
            final ca = mid(t.c, t.a);
            return [
              Tri(t.a, ab, ca, t.color),
              Tri(ab, t.b, bc, t.color),
              Tri(ca, bc, t.c, t.color),
              Tri(ab, bc, ca, t.color),
            ];
          }(),
      ];
    }
    return TriMesh(tris);
  }
}

/// Ort einer Ecke beim Verrunden, [m] = 0 (Form) bis 1 (Kugel).
/// Zuerst fallen die Ecken radial auf die Kugel ([radial] liegt auf demselben Strahl wie [form]),
/// Spitzen sinken also nach innen, Täler steigen; erst am Ende gleiten sie tangential
/// auf ihren gleichmäßig verteilten Platz [sphere].
Vector3 morphPosition(Vector3 form, Vector3 radial, Vector3 sphere, double m) {
  if (m <= 0) return form.clone();
  if (m >= 1) return sphere.clone();
  double smooth(double x) {
    final c = x.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }

  // Jede Ecke nähert sich der Kugel stetig: Spitzen sinken, Täler steigen, ohne Durchschwingen.
  final rForm = form.length;
  final r = rForm + (radial.length - rForm) * smooth(m / 0.9);
  final onRay = form.normalized() * r;
  final settle = smooth((m - 0.5) / 0.5);
  return Vector3(
    onRay.x + (sphere.x - onRay.x) * settle,
    onRay.y + (sphere.y - onRay.y) * settle,
    onRay.z + (sphere.z - onRay.z) * settle,
  );
}
