import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart';

import 'scene_object.dart';
import 'tri_mesh.dart';

/// Eine auswählbare Abbildung: Beschriftung und die Objekte der Szene.
class ShapeInfo {
  const ShapeInfo(this.id, this.label, this.build);

  final String id;
  final String label;
  final List<SceneObject> Function() build;
}

/// Katalog der Abbildungen. Neue Abbildung = neuer Eintrag.
final shapeCatalog = <ShapeInfo>[
  const ShapeInfo('hildegard-orgon', 'Hildegard-Sterne', _hildegardStars),
  const ShapeInfo('gouda-pyramide', 'Gouda-Pyramide', _goudaPyramide),
  const ShapeInfo('gurken-spule', 'Gurken', _gurken),
  const ShapeInfo('zinnfolienhut', 'Zinnfolie', _zinnfolie),
];

ShapeInfo shapeById(String id) => shapeCatalog.firstWhere(
  (s) => s.id == id,
  orElse: () => shapeCatalog.first,
);

/// Eigenes Bewegungsmuster je Objekt, deterministisch aus dem Index.
ObjectMotion _motionFor(int index) {
  final r = Random(index * 31 + 7);
  return ObjectMotion(
    driftPhaseX: r.nextDouble() * 2 * pi,
    driftPhaseY: r.nextDouble() * 2 * pi,
  );
}

SceneObject _object(
  TriMesh mesh,
  int index,
  double ax,
  double ay,
  double radius,
  Color neutral, {
  Matrix4? rest,
}) {
  final posed = rest == null ? mesh : mesh.transformed(rest);
  return SceneObject(
    mesh: posed.normalized(),
    anchorX: ax,
    anchorY: ay,
    radius: radius,
    motion: _motionFor(index),
    neutral: neutral,
  );
}

/// Objekt mit zwei Konfigurationen desselben Eckenbestands: ebene Form (flach geteilt) und
/// Kugel (geodätisch geteilt aus den auf die Kugel projizierten Basisdreiecken).
SceneObject _twoShapeObject(
  TriMesh base,
  int levels,
  int index,
  double ax,
  double ay,
  double radius,
  Color neutral, {
  Matrix4? rest,
}) {
  final normalized = (rest == null ? base : base.transformed(rest))
      .normalized();
  final flat = normalized.subdivided(levels);
  final r = flat.meanRadius;
  final round = normalized
      .projectedToSphere(r)
      .subdivided(levels, sphereRadius: r);
  return SceneObject(
    mesh: flat,
    round: round,
    anchorX: ax,
    anchorY: ay,
    radius: radius,
    motion: _motionFor(index),
    neutral: neutral,
  );
}

// --- Hildegard: Tetraedersterne (Stella octangula) -------------------------------------------

const _starNeutral = Color(0xFFB4BEC8);

/// Stella octangula (exakter Stern, alle Flächen eben; nach dem Teilen entsteht ein gleichmäßiges Gitter,
/// das als Kugel projiziert ebenfalls gleichmäßig verteilte Ecken liefert): Oktaeder (Ecken auf den Achsen) mit acht Tetraeder-Spitzen auf den
/// Würfelecken. Die Spitzenflächen liegen in einer Ebene, wie beim echten Tetraederstern.
TriMesh _stellaOctangula() {
  const light = Color(0xFFD9DFE5);
  const mid = _starNeutral;
  const dark = Color(0xFF8F9BA8);
  final tris = <Tri>[];
  for (final sx in [-1.0, 1.0]) {
    for (final sy in [-1.0, 1.0]) {
      for (final sz in [-1.0, 1.0]) {
        final tip = Vector3(sx, sy, sz);
        final ox = Vector3(sx, 0, 0);
        final oy = Vector3(0, sy, 0);
        final oz = Vector3(0, 0, sz);
        tris
          ..add(Tri(tip, ox, oy, light))
          ..add(Tri(tip, oy, oz, mid))
          ..add(Tri(tip, oz, ox, dark));
      }
    }
  }
  return TriMesh(tris);
}

/// Ruhelage: Blick entlang einer dreizähligen Achse, so sieht der Stern in 2D wie ein Hexagramm aus.
Matrix4 _alignDiagonalToViewer() => Matrix4.compose(
  Vector3.zero(),
  Quaternion.fromTwoVectors(Vector3(1, 1, 1).normalized(), Vector3(0, 0, 1)),
  Vector3.all(1),
);

List<SceneObject> _hildegardStars() {
  final rest = _alignDiagonalToViewer();
  SceneObject star(int i, double ax, double ay, double radius, int levels) =>
      _twoShapeObject(
        _stellaOctangula(),
        levels,
        i,
        ax,
        ay,
        radius,
        _starNeutral,
        rest: rest,
      );
  return [
    star(0, 0, 0, 0.30, 3),
    star(1, -0.72, -0.62, 0.13, 2),
    star(2, 0.72, -0.62, 0.13, 2),
    star(3, -0.72, 0.62, 0.13, 2),
    star(4, 0.72, 0.62, 0.13, 2),
  ];
}

// --- Gouda-Pyramide ---------------------------------------------------------------------------

const _goudaNeutral = Color(0xFFE8B23A);

List<SceneObject> _goudaPyramide() {
  final apex = Vector3(0, -1, 0);
  final base = [
    Vector3(-0.9, 0.6, -0.9),
    Vector3(0.9, 0.6, -0.9),
    Vector3(0.9, 0.6, 0.9),
    Vector3(-0.9, 0.6, 0.9),
  ];
  const gold = Color(0xFFF2C14E);
  const rind = Color(0xFFC48A12);
  final mesh = TriMesh([
    for (var i = 0; i < 4; i++) Tri(apex, base[i], base[(i + 1) % 4], gold),
    Tri(base[0], base[1], base[2], rind),
    Tri(base[0], base[2], base[3], rind),
  ]);
  final rest = Matrix4.identity()
    ..rotateX(0.35)
    ..rotateY(0.6);
  return [_twoShapeObject(mesh, 3, 0, 0, 0, 0.34, _goudaNeutral, rest: rest)];
}

// --- Gurken -----------------------------------------------------------------------------------

const _gurkeNeutral = Color(0xFF648520);

/// Gurke: Ringe entlang der x-Achse, Radius läuft zu den Enden auf null aus.
TriMesh _gurke() {
  const green = Color(0xFF6B8E23);
  const darkGreen = Color(0xFF557418);
  const rings = 10;
  const sides = 10;
  Vector3 point(int ring, int side) {
    final x = -1 + 2 * ring / rings;
    final r = 0.24 * sqrt(max(0.0, 1 - pow(x, 4)));
    final a = 2 * pi * side / sides;
    return Vector3(x, cos(a) * r, sin(a) * r);
  }

  final tris = <Tri>[];
  for (var i = 0; i < rings; i++) {
    for (var j = 0; j < sides; j++) {
      final color = j.isEven ? green : darkGreen;
      final p00 = point(i, j);
      final p01 = point(i, j + 1);
      final p10 = point(i + 1, j);
      final p11 = point(i + 1, j + 1);
      tris
        ..add(Tri(p00, p10, p11, color))
        ..add(Tri(p00, p11, p01, color));
    }
  }
  return TriMesh(tris);
}

List<SceneObject> _gurken() {
  final rest = Matrix4.identity()
    ..rotateX(0.25)
    ..rotateY(0.45);
  return [
    for (var i = 0; i < 3; i++)
      _object(_gurke(), i, 0, (i - 1) * 0.62, 0.30, _gurkeNeutral, rest: rest),
  ];
}

// --- Zinnfolie --------------------------------------------------------------------------------

const _foilNeutral = Color(0xFFD2D5DA);

/// Zerknittertes Folienknäuel: Ikosaeder, einmal geteilt, radial verknautscht.
TriMesh _foilBall(int seed) {
  final rnd = Random(seed);
  final t = (1 + sqrt(5)) / 2;
  final v = [
    for (final (a, b, c) in [
      (-1.0, t, 0.0),
      (1.0, t, 0.0),
      (-1.0, -t, 0.0),
      (1.0, -t, 0.0),
      (0.0, -1.0, t),
      (0.0, 1.0, t),
      (0.0, -1.0, -t),
      (0.0, 1.0, -t),
      (t, 0.0, -1.0),
      (t, 0.0, 1.0),
      (-t, 0.0, -1.0),
      (-t, 0.0, 1.0),
    ])
      Vector3(a, b, c).normalized(),
  ];
  const faces = [
    [0, 11, 5],
    [0, 5, 1],
    [0, 1, 7],
    [0, 7, 10],
    [0, 10, 11],
    [1, 5, 9],
    [5, 11, 4],
    [11, 10, 2],
    [10, 7, 6],
    [7, 1, 8],
    [3, 9, 4],
    [3, 4, 2],
    [3, 2, 6],
    [3, 6, 8],
    [3, 8, 9],
    [4, 9, 5],
    [2, 4, 11],
    [6, 2, 10],
    [8, 6, 7],
    [9, 8, 1],
  ];
  Color grey() {
    final g = 170 + rnd.nextInt(80);
    return Color.fromARGB(255, g, g, min(255, g + 6));
  }

  final base = TriMesh([
    for (final f in faces) Tri(v[f[0]], v[f[1]], v[f[2]], grey()),
  ]).subdivided(1);
  final s1 = rnd.nextDouble() * 6;
  final s2 = rnd.nextDouble() * 6;
  Vector3 crumple(Vector3 p) {
    final n =
        sin(5.1 * p.x + s1) * cos(4.3 * p.y + s2) +
        0.5 * sin(7.7 * p.z + s1 + s2);
    return p.normalized()..scale(1 + 0.22 * n);
  }

  return TriMesh([
    for (final tri in base.tris)
      Tri(crumple(tri.a), crumple(tri.b), crumple(tri.c), tri.color),
  ]);
}

List<SceneObject> _zinnfolie() {
  final rnd = Random(11);
  return [
    for (var i = 0; i < 9; i++)
      _object(
        _foilBall(i + 3),
        i,
        (i % 3 - 1) * 0.55 + (rnd.nextDouble() - 0.5) * 0.2,
        ((i ~/ 3) - 1) * 0.6 + (rnd.nextDouble() - 0.5) * 0.15,
        0.10 + 0.04 * rnd.nextDouble(),
        _foilNeutral,
      ),
  ];
}
