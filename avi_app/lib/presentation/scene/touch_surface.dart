import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Unterscheidet Antippen und Ziehen (Finger wie Maus) und hält die Seite dabei vom Scrollen ab.
class TouchSurface extends StatefulWidget {
  const TouchSurface({
    super.key,
    required this.onTap,
    required this.onDrag,
    required this.onDown,
    required this.onRelease,
    required this.child,
  });

  /// Antippen, mit der Bildschirmposition.
  final ValueChanged<Offset> onTap;

  /// [start] ist der Aufsetzpunkt, [from] und [to] der letzte Bewegungsschritt.
  final void Function(Offset start, Offset from, Offset to) onDrag;
  final VoidCallback onDown;

  /// Ende eines Ziehens mit der Geschwindigkeit beim Loslassen (Pixel/s).
  final void Function(Offset finger, Offset velocity) onRelease;
  final Widget child;

  @override
  State<TouchSurface> createState() => _TouchSurfaceState();
}

class _TouchSurfaceState extends State<TouchSurface> {
  int? _pointer;
  Offset _start = Offset.zero;
  Offset _last = Offset.zero;
  bool _dragging = false;
  late VelocityTracker _velocity;

  void _down(PointerDownEvent e) {
    if (_pointer != null) return; // nur der erste Finger zählt
    _pointer = e.pointer;
    _start = _last = e.localPosition;
    _dragging = false;
    _velocity = VelocityTracker.withKind(e.kind)
      ..addPosition(e.timeStamp, e.localPosition);
    widget.onDown();
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    _velocity.addPosition(e.timeStamp, e.localPosition);
    final slop = computeHitSlop(e.kind, null);
    _dragging = _dragging || (e.localPosition - _start).distance > slop;
    if (!_dragging) return;
    widget.onDrag(_start, _last, e.localPosition);
    _last = e.localPosition;
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    if (!_dragging) return widget.onTap(e.position);
    _velocity.addPosition(e.timeStamp, e.localPosition);
    widget.onRelease(e.localPosition, _velocity.getVelocity().pixelsPerSecond);
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer == _pointer) _pointer = null;
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    gestures: {
      EagerGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
            EagerGestureRecognizer.new,
            (_) {},
          ),
    },
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _cancel,
      child: widget.child,
    ),
  );
}
