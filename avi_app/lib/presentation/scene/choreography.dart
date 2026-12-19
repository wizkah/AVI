import 'dart:math';

import 'scene_object.dart';

/// Lage eines einzelnen Objekts zu einem Zeitpunkt. Winkel in Radiant.
class Pose {
  const Pose({
    this.yaw = 0,
    this.pitch = 0,
    this.roll = 0,
    this.shiftX = 0,
    this.shiftY = 0,
    this.scale = 1,
  });

  final double yaw; // Gier: um die eigene Y-Achse
  final double pitch; // Nick: um die eigene X-Achse
  final double roll; // Roll: um die Z-Achse (Bildschirmnormale)

  /// Verschiebung gegenüber dem Ankerpunkt, Anteil der halben Breite/Höhe.
  final double shiftX;
  final double shiftY;
  final double scale;
}

/// Ruhelage eines Objekts: nur in der Bildebene verdreht und leicht aus dem Ankerpunkt versetzt.
Pose restPose(ObjectMotion m) => Pose(
  roll: m.driftPhaseY,
  shiftX: 0.05 * sin(m.driftPhaseX),
  shiftY: 0.05 * cos(m.driftPhaseY),
  scale: 1 + 0.05 * sin(m.driftPhaseX),
);

/// Dauer eines Durchgangs Stern → Kugel → Stern.
const morphCycleSeconds = 4.0;
const _starSeconds = 0.7;
const _changeSeconds = 1.5;
const _sphereSeconds = 0.3;

/// Verrundung 0..1 zum Zeitpunkt [t]: läuft von selbst, alle Objekte im Gleichtakt.
double morphRoundness(double t) {
  double smooth(double x) {
    final c = x.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }

  final u = t % morphCycleSeconds;
  const sphereStart = _starSeconds + _changeSeconds;
  const growStart = sphereStart + _sphereSeconds;
  if (u < sphereStart) return smooth((u - _starSeconds) / _changeSeconds);
  if (u < growStart) return 1;
  return 1 - smooth((u - growStart) / _changeSeconds);
}
