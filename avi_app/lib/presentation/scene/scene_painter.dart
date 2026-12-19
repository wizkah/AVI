import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart';

import 'choreography.dart';
import 'object_layout.dart';
import 'scene_interaction.dart';
import 'scene_object.dart';
import 'tri_mesh.dart';

/// Zeichnet alle Objekte, jedes um den eigenen Schwerpunkt bewegt (und ggf. zur Kugel verrundet).
/// Perspektivisch; Licht aus links oben.
class ScenePainter extends CustomPainter {
  ScenePainter({
    required this.objects,
    required this.time,
    required this.glow,
    required this.interaction,
  }) : super(repaint: Listenable.merge([time, interaction]));

  final List<SceneObject> objects;
  final ValueListenable<double> time;
  final double glow;
  final SceneInteraction interaction;

  static const _background = Color(0xFFEEF1F4);
  static const _cameraDistance = 4.0;
  static final _light = Vector3(-0.45, -0.55, 0.7)..normalize();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(area, const Radius.circular(12)));
    canvas.drawRect(area, Paint()..color = _background);
    for (var i = 0; i < objects.length; i++) {
      _paintObject(canvas, size, i);
    }
    _paintAura(canvas, area);
    canvas.restore();
  }

  void _paintObject(Canvas canvas, Size size, int index) {
    final o = objects[index];
    final pose = restPose(o.motion);
    final m = morphRoundness(time.value);
    final rotation = interaction
        .rotationOf(index)
        .multiplied(
          Matrix4.identity()
            ..rotateZ(pose.roll)
            ..rotateX(pose.pitch)
            ..rotateY(pose.yaw),
        );
    final (:center, :unit) = layoutOf(o, pose, size);

    final faces = <_Face>[];
    for (var i = 0; i < o.mesh.length; i++) {
      final face = _face(o, i, m, rotation, center, unit);
      if (face != null) {
        faces.add(face);
      }
    }
    faces.sort((p, q) => p.depth.compareTo(q.depth)); // fern zuerst
    _drawFaces(canvas, faces);
  }

  /// Ein Aufruf pro Objekt statt eines je Dreieck; ohne Kantenglättung entstehen keine Nähte.
  void _drawFaces(Canvas canvas, List<_Face> faces) {
    if (faces.isEmpty) return;
    final positions = <Offset>[];
    final colors = <Color>[];
    for (final f in faces) {
      positions.addAll(f.points);
      colors.addAll([f.color, f.color, f.color]);
    }
    final vertices = ui.Vertices(
      ui.VertexMode.triangles,
      positions,
      colors: colors,
    );
    canvas.drawVertices(vertices, BlendMode.srcOver, Paint());
    vertices.dispose();
  }

  _Face? _face(
    SceneObject o,
    int i,
    double m,
    Matrix4 rotation,
    Offset center,
    double unit,
  ) {
    final from = o.mesh.tris[i];
    final radial = o.radialMesh.tris[i];
    final to = o.roundMesh.tris[i];
    final a = rotation.transform3(morphPosition(from.a, radial.a, to.a, m));
    final b = rotation.transform3(morphPosition(from.b, radial.b, to.b, m));
    final c = rotation.transform3(morphPosition(from.c, radial.c, to.c, m));
    final normal = (b - a).cross(c - a);
    if (normal.length2 < 1e-10) return null; // entartet (Pol einer Gurke)
    normal.normalize();
    if (normal.z < 0) {
      normal.scale(-1); // zweiseitig: immer dem Betrachter zugewandt
    }
    final k = 0.5 + 0.7 * normal.dot(_light).clamp(0.0, 1.0);
    final base = Color.lerp(from.color, o.neutral, 0.8 * m)!;
    return _Face(
      [
        _project(a, center, unit),
        _project(b, center, unit),
        _project(c, center, unit),
      ],
      (a.z + b.z + c.z) / 3,
      Color.from(
        alpha: 1,
        red: (base.r * k).clamp(0.0, 1.0),
        green: (base.g * k).clamp(0.0, 1.0),
        blue: (base.b * k).clamp(0.0, 1.0),
      ),
    );
  }

  Offset _project(Vector3 v, Offset center, double unit) {
    final f = _cameraDistance / (_cameraDistance - v.z);
    return center + Offset(v.x * f, v.y * f) * unit;
  }

  void _paintAura(Canvas canvas, Rect area) {
    final pulse = 0.85 + 0.15 * sin(time.value * 3);
    final radius = area.longestSide * (0.3 + 0.3 * glow) * pulse;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.lerp(const Color(0x0000FFAA), const Color(0x669B5CFF), glow)!,
          const Color(0x00000000),
        ],
      ).createShader(Rect.fromCircle(center: area.center, radius: radius));
    canvas.drawCircle(area.center, radius, paint);
  }

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.glow != glow ||
      !identical(old.objects, objects) ||
      !identical(old.interaction, interaction);
}

class _Face {
  const _Face(this.points, this.depth, this.color);
  final List<Offset> points;
  final double depth;
  final Color color;
}
