import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'choreography.dart';
import 'object_layout.dart';
import 'scene_interaction.dart';
import 'scene_object.dart';
import 'scene_painter.dart';
import 'shapes.dart';
import 'stroke.dart';
import 'touch_surface.dart';

/// Hält Zeit (Ticker) und Berührungszustand. Die Figur wandelt von selbst ihre Form.
class AnimatedScene extends StatefulWidget {
  const AnimatedScene({
    super.key,
    required this.shapeId,
    required this.glow,
    required this.onTap,
  });

  final String shapeId;
  final double glow;
  final ValueChanged<Offset> onTap;

  @override
  State<AnimatedScene> createState() => _AnimatedSceneState();
}

class _AnimatedSceneState extends State<AnimatedScene>
    with SingleTickerProviderStateMixin {
  late List<SceneObject> _objects = shapeById(widget.shapeId).build();
  late var _interaction = SceneInteraction(_objects.length);
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;
  Stroke? _stroke;
  int _turn = 0;
  bool _caught = false;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _time.value += dt;
    _interaction.advance(dt);
  }

  /// Aufsetzen hält eine laufende Bewegung an; dieses Antippen öffnet dann nichts.
  void _onDown() {
    _caught = _interaction.isFlinging;
    _interaction.grab();
    _turn = 0;
  }

  void _onTap(Offset position) {
    if (!_caught) widget.onTap(position);
  }

  /// Ziehen bewegt alle Objekte; die Bahn entscheidet über 2D oder 3D.
  void _onDrag(Size size, Offset start, Offset from, Offset to) {
    if (from == start) _stroke = Stroke(start);
    final segment = _stroke?.add(to);
    if (segment == null) return;
    _turn = segment.turn;
    _interaction.move(segment, to, _centers(size), _reach(size));
  }

  void _onRelease(Size size, Offset finger, Offset velocity) =>
      _interaction.fling(
        velocity,
        turn: _turn,
        finger: finger,
        centers: _centers(size),
        reach: _reach(size),
      );

  List<Offset> _centers(Size size) => [
    for (final o in _objects) layoutOf(o, restPose(o.motion), size).center,
  ];

  double _reach(Size size) => size.shortestSide * 0.7;

  @override
  void didUpdateWidget(AnimatedScene old) {
    super.didUpdateWidget(old);
    if (old.shapeId != widget.shapeId) {
      _objects = shapeById(widget.shapeId).build();
      _interaction.dispose();
      _interaction = SceneInteraction(_objects.length);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _interaction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => TouchSurface(
      onTap: _onTap,
      onDown: _onDown,
      onRelease: (finger, velocity) =>
          _onRelease(box.biggest, finger, velocity),
      onDrag: (start, from, to) => _onDrag(box.biggest, start, from, to),
      child: CustomPaint(
        size: box.biggest,
        painter: ScenePainter(
          objects: _objects,
          time: _time,
          glow: widget.glow,
          interaction: _interaction,
        ),
      ),
    ),
  );
}
