import 'dart:math';

import 'package:avi_app/presentation/scene/choreography.dart';
import 'package:avi_app/presentation/scene/shapes.dart';
import 'package:avi_app/presentation/scene/tri_mesh.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  final hildegard = shapeById('hildegard-orgon').build();

  test('Hildegard: fünf Objekte mit je eigenem Schwerpunkt im Ursprung', () {
    expect(hildegard.length, 5);
    for (final o in hildegard) {
      expect(o.mesh.centroid.length, lessThan(1e-6));
    }
  });

  test('jedes Objekt hat eigene Drehraten', () {
    final yaws = hildegard.map((o) => o.motion.driftPhaseX).toSet();
    expect(yaws.length, hildegard.length);
  });

  test('Anzahl Objekte je Abbildung', () {
    expect(shapeById('gouda-pyramide').build().length, 1);
    expect(shapeById('gurken-spule').build().length, 3);
    expect(shapeById('zinnfolienhut').build().length, 9);
  });

  test('Stern: exakter Tetraederstern mit 8 Spitzen und ebenen Flächen', () {
    final big = hildegard.first.mesh;
    expect(big.length, 24 * 64);
    final maxR = big.vertices.map((v) => v.length).reduce(max);
    expect(maxR, closeTo(1, 1e-6));
    final tips = big.vertices.where((v) => (v.length - maxR).abs() < 1e-6);
    expect(tips.map((v) => v.toString()).toSet().length, 8);

    // Ebenheit: je 64 Unterdreiecke eines Ursprungsdreiecks sind koplanar.
    for (var g = 0; g < big.length; g += 64) {
      final t0 = big.tris[g];
      final n0 = (t0.b - t0.a).cross(t0.c - t0.a)..normalize();
      for (var i = g; i < g + 64; i++) {
        final t = big.tris[i];
        final n = (t.b - t.a).cross(t.c - t.a)..normalize();
        expect(
          n.dot(n0).abs(),
          closeTo(1, 1e-9),
          reason: 'Gruppe $g, Dreieck $i',
        );
      }
    }
  });

  test(
    'Kugelform: alle Ecken exakt auf einer Kugel, ähnlich große Dreiecke',
    () {
      final o = hildegard.first;
      final r = o.sphereRadius;
      expect(o.roundMesh.length, o.mesh.length);
      for (final v in o.roundMesh.vertices) {
        expect(v.length, closeTo(r, 1e-9));
      }
      final areas = o.roundMesh.tris.map((t) => t.area).where((a) => a > 0);
      expect(areas.reduce(max) / areas.reduce(min), lessThan(3));
    },
  );

  test('Teilen vervierfacht die Dreiecke', () {
    expect(shapeById('gouda-pyramide').build().first.mesh.length, 6 * 64);
  });

  test('Spitzen liegen im Stern außen, die Kugel ist kleiner', () {
    final o = hildegard.first;
    expect(o.sphereRadius, lessThan(1));
    expect(o.sphereRadius, greaterThan(0.4));
  });

  test('Verwandlung läuft von selbst: Stern, Kugel, Stern', () {
    expect(morphRoundness(0), 0);
    expect(morphRoundness(1.5), inExclusiveRange(0, 1));
    expect(morphRoundness(2.3), 1);
    expect(morphRoundness(3.3), inExclusiveRange(0, 1));
    expect(morphRoundness(morphCycleSeconds), 0);
  });

  test('Eulerdrehung erhält Abstände zum Schwerpunkt', () {
    final p = restPose(hildegard.first.motion);
    final m = Matrix4.identity()
      ..rotateZ(p.roll)
      ..rotateX(p.pitch)
      ..rotateY(p.yaw);
    final v = Vector3(0.3, -0.4, 0.5);
    expect(m.transformed3(v).length, closeTo(v.length, 1e-9));
  });

  test(
    'Spitzen fallen radial nach innen: gleiche Richtung, Radius sinkt stetig',
    () {
      final o = hildegard.first;
      final i = [for (var k = 0; k < o.mesh.length; k++) k].reduce(
        (a, b) => o.mesh.tris[a].a.length >= o.mesh.tris[b].a.length ? a : b,
      );
      final tip = o.mesh.tris[i].a;
      var last = double.infinity;
      for (final m in [0.0, 0.2, 0.4, 0.55]) {
        final p = morphPosition(
          tip,
          o.radialMesh.tris[i].a,
          o.roundMesh.tris[i].a,
          m,
        );
        expect(p.length, lessThan(last));
        expect(
          p.normalized().dot(tip.normalized()),
          closeTo(1, 1e-9),
          reason: 'm=$m',
        );
        last = p.length;
      }
      // Am Ende genau auf der Kugel an ihrem gleichmäßigen Platz.
      final end = morphPosition(
        tip,
        o.radialMesh.tris[i].a,
        o.roundMesh.tris[i].a,
        1,
      );
      expect(end.length, closeTo(o.sphereRadius, 1e-9));
    },
  );

  test('Täler steigen beim Verrunden nach außen', () {
    final o = hildegard.first;
    final i = [for (var k = 0; k < o.mesh.length; k++) k].reduce(
      (a, b) => o.mesh.tris[a].a.length <= o.mesh.tris[b].a.length ? a : b,
    );
    final valley = o.mesh.tris[i].a;
    final mid = morphPosition(
      valley,
      o.radialMesh.tris[i].a,
      o.roundMesh.tris[i].a,
      0.5,
    );
    expect(mid.length, greaterThan(valley.length));
  });

  test('Alle Objekte formen sich im Gleichtakt (eine Funktion der Zeit)', () {
    expect(morphRoundness(2.3), 1);
    expect(morphRoundness(0), 0);
  });
}
