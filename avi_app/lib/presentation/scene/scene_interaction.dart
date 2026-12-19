import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:vector_math/vector_math_64.dart';

import 'stroke.dart';

/// Was die Berührung bewirkt hat: Drehung je Objekt samt Schwung.
class SceneInteraction extends ChangeNotifier {
  SceneInteraction(int objectCount)
    : _orientations = List.generate(objectCount, (_) => Matrix4.identity());

  static const _radiansPerPixel = 0.012;

  /// Auch das fernste Objekt bewegt sich noch sichtbar.
  static const _slowest = 0.15;

  final List<Matrix4> _orientations;
  _Fling? _fling;

  /// Ab dieser Geschwindigkeit (Pixel/s) steht alles wieder.
  static const _standstill = 15.0;
  static const _fastest = 1500.0;

  /// Sekunden, in denen der Schwung auf rund ein Drittel abklingt.
  static const _decay = 1.2;

  bool get isFlinging => _fling != null;

  /// Zusätzliche Drehung eines Objekts durch Ziehen, im Bildschirmsystem.
  Matrix4 rotationOf(int index) => _orientations[index];

  void advance(double seconds) => _advanceFling(seconds);

  /// Schwung beim Loslassen: die Bewegung läuft mit [velocity] (Pixel/s) weiter und klingt ab.
  void fling(
    Offset velocity, {
    required int turn,
    required Offset finger,
    required List<Offset> centers,
    required double reach,
  }) {
    final speed = velocity.distance;
    if (speed < _standstill) return;
    _fling = _Fling(
      velocity * (min(speed, _fastest) / speed),
      turn,
      finger,
      centers,
      reach,
    );
  }

  /// Festhalten: der Schwung ist sofort weg.
  void grab() => _fling = null;

  void _advanceFling(double seconds) {
    final f = _fling;
    if (f == null) return;
    move(
      (delta: f.velocity * seconds, turn: f.turn),
      f.finger,
      f.centers,
      f.reach,
    );
    f.velocity *= exp(-seconds / _decay);
    if (f.velocity.distance < _standstill) _fling = null;
  }

  /// Bewegt alle Objekte, jedes um den eigenen Schwerpunkt, umso langsamer, je ferner der Finger.
  /// [reach] ist der Abstand in Pixeln, bei dem sich ein Objekt halb so schnell dreht.
  void move(
    Segment segment,
    Offset finger,
    List<Offset> centers,
    double reach,
  ) {
    for (var i = 0; i < _orientations.length; i++) {
      final d = (finger - centers[i]).distance / reach;
      final speed = max(_slowest, 1 / (1 + d * d));
      _orientations[i] = _turn(
        segment,
        finger - centers[i],
        speed,
      ).multiplied(_orientations[i]);
    }
    notifyListeners();
  }

  /// Kreisen dreht in der Bildebene (2D), Streichen kippt im Raum (3D, Oberfläche folgt dem Finger).
  Matrix4 _turn(Segment s, Offset arm, double speed) {
    final gain = _radiansPerPixel * speed;
    return s.turn != 0
        ? (Matrix4.identity()
            ..rotateZ(_spinSense(s, arm) * s.delta.distance * gain))
        : (Matrix4.identity()
            ..rotateY(s.delta.dx * gain)
            ..rotateX(-s.delta.dy * gain));
  }

  /// Drehsinn wie bei einem angestoßenen Rad: Er folgt der Seite, an der der Finger vorbeistreicht.
  /// Zielt die Bewegung genau durch den Schwerpunkt, gilt der Umlaufsinn der Geste.
  double _spinSense(Segment s, Offset arm) {
    final torque = arm.dx * s.delta.dy - arm.dy * s.delta.dx;
    return torque.abs() < 1e-9 ? s.turn.toDouble() : torque.sign;
  }
}

class _Fling {
  _Fling(this.velocity, this.turn, this.finger, this.centers, this.reach);

  Offset velocity;
  final int turn;
  final Offset finger;
  final List<Offset> centers;
  final double reach;
}
