import 'dart:math';

import 'package:avi_app/presentation/scene/scene_interaction.dart';
import 'package:avi_app/presentation/scene/stroke.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math_64.dart';

List<int> _turns(Offset Function(int) path) {
  final stroke = Stroke(path(0));
  return [for (var i = 1; i <= 30; i++) stroke.add(path(i))!.turn];
}

/// Drehwinkel aus der Spur der Drehmatrix.
double _angle(Matrix4 m) =>
    acos(((m.getRotation().trace() - 1) / 2).clamp(-1.0, 1.0));

void main() {
  test('Streichen ist 3D, Kreisen ist 2D in Umlaufrichtung', () {
    expect(_turns((i) => Offset(i * 12.0, i * 3.0)), everyElement(0));
    Offset circle(int i, int sign) =>
        Offset(cos(sign * i * 0.25), sin(sign * i * 0.25)) * 60;
    expect(_turns((i) => circle(i, 1)).last, 1);
    expect(_turns((i) => circle(i, -1)).last, -1);
  });

  test('Alle Objekte bewegen sich, ferne langsamer', () {
    final i = SceneInteraction(3)
      ..move(
        (delta: const Offset(20, 0), turn: 0),
        Offset.zero,
        const [Offset.zero, Offset(200, 0), Offset(5000, 0)],
        200,
      );
    final angles = [for (var k = 0; k < 3; k++) _angle(i.rotationOf(k))];
    expect(angles[0], greaterThan(angles[1]));
    expect(angles[1], greaterThan(angles[2]));
    expect(angles[2], greaterThan(0));
  });

  test('Schwung läuft nach, klingt ab und lässt sich festhalten', () {
    SceneInteraction thrown() => SceneInteraction(1)
      ..fling(
        const Offset(400, 0),
        turn: 0,
        finger: Offset.zero,
        centers: const [Offset.zero],
        reach: 200,
      );
    final i = thrown()..advance(0.1);
    final first = i.rotationOf(0);
    expect(first, isNot(Matrix4.identity()));
    for (var k = 0; k < 100; k++) {
      i.advance(0.1);
    }
    expect(i.isFlinging, isFalse);

    final held = thrown()
      ..grab()
      ..advance(0.1);
    expect(held.rotationOf(0), Matrix4.identity());
  });

  test('Kreisen: Objekte beiderseits des Fingers drehen gegenläufig', () {
    final i = SceneInteraction(2)
      ..move(
        (delta: const Offset(20, 0), turn: 1),
        Offset.zero,
        const [Offset(0, 100), Offset(0, -100)],
        200,
      );
    // Finger zieht nach rechts: oberhalb des unteren Objekts = im Uhrzeigersinn.
    double sense(int k) => i.rotationOf(k).transform3(Vector3(1, 0, 0)).y.sign;
    expect(sense(0), 1);
    expect(sense(1), -1);
  });

  test('Kreisen lässt die Bildtiefe unberührt', () {
    final i = SceneInteraction(1)
      ..move(
        (delta: const Offset(20, 0), turn: 1),
        Offset.zero,
        const [Offset.zero],
        200,
      );
    final z = i.rotationOf(0).transform3(Vector3(0, 0, 1));
    expect(z.z, closeTo(1, 1e-9));
  });
}
