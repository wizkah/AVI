import 'dart:math';
import 'dart:ui';

/// Ein Wegstück der Geste: gerade ([turn] = 0) oder kreisend ([turn] = ±1, +1 im Uhrzeigersinn).
typedef Segment = ({Offset delta, int turn});

/// Liest aus der Fingerbahn, ob gestrichen (3D) oder gekreist (2D) wird.
class Stroke {
  Stroke(Offset start) : _last = start;

  static const _step = 10.0;

  /// Mittlere Richtungsänderung je Wegstück; entspricht Kreisen bis rund 140 px Radius.
  static const _circling = 0.07;

  Offset _last;
  double? _heading;
  double _curve = 0;

  /// Liefert erst ein Wegstück, wenn genug Weg zusammengekommen ist.
  Segment? add(Offset point) {
    final delta = point - _last;
    if (delta.distance < _step) return null;
    _last = point;
    _follow(delta.direction, delta.distance / _step);
    final turn = _curve.abs() < _circling ? 0 : _curve.sign.toInt();
    return (delta: delta, turn: turn);
  }

  void _follow(double heading, double steps) {
    final previous = _heading;
    _heading = heading;
    if (previous == null) return;
    final change = atan2(sin(heading - previous), cos(heading - previous));
    // Kehrtwenden beim Hin-und-her-Wischen sind kein Kreisen.
    if (change.abs() > pi / 2) return;
    _curve += 0.35 * (change / steps - _curve);
  }
}
