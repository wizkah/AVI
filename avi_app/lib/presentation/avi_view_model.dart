import 'dart:async';

import 'package:rxdart/rxdart.dart';

import '../domain/entities/design.dart';
import 'display.dart';
import '../domain/entities/params.dart';
import '../domain/entities/telemetry.dart';
import '../domain/usecases/list_designs.dart';
import '../domain/usecases/run_simulation.dart';

class AviViewModel {
  AviViewModel(this._listDesigns, this._runSimulation);

  static const historyLength = 120;

  final ListDesigns _listDesigns;
  final RunSimulation _runSimulation;

  final _designs = BehaviorSubject<List<Design>>();
  final _selectedId = BehaviorSubject<String>();
  final _params = BehaviorSubject<Params>.seeded(Params.initial);
  final _display = BehaviorSubject<Display>.seeded(
    const ImageDisplay('hildegard-orgon'),
  );

  Stream<List<Design>> get designs$ => _designs;
  Stream<Params> get params$ => _params;
  Stream<Display> get display$ => _display;

  // Hot streams: einmal verbunden in init(), unabhängig von der Zahl der Zuhörer.
  // (refCount würde die Single-Subscription-Quellen erneut abonnieren.)
  late final ValueConnectableStream<Design> _selected =
      Rx.combineLatest2<List<Design>, String, Design>(
        _designs,
        _selectedId,
        (all, id) => all.firstWhere((d) => d.id == id),
      ).publishValue();

  late final ValueConnectableStream<Telemetry> _telemetry = _selectedId
      .distinct()
      .switchMap((id) => _runSimulation(id, _params))
      .publishValue();

  late final ValueConnectableStream<List<double>> _history = _selectedId
      .distinct()
      .switchMap(
        (_) => _telemetry.scan<List<double>>(
          (acc, t, _) => [
            if (acc.length >= historyLength) ...acc.skip(1) else ...acc,
            t.vrilResonance,
          ],
          const [],
        ),
      )
      .publishValue();

  final _connections = <StreamSubscription<Object?>>[];

  Stream<Design> get selected$ => _selected;
  Stream<Telemetry> get telemetry$ => _telemetry;
  Stream<List<double>> get history$ => _history;

  Future<void> init() async {
    _connections.addAll([
      _selected.connect(),
      _telemetry.connect(),
      _history.connect(),
    ]);
    final all = await _listDesigns();
    _designs.add(all);
    _selectedId.add(all.first.id);
  }

  void selectDesign(String id) => _selectedId.add(id);

  /// Eine Abbildung wählt zugleich die gleichnamige Bauweise (Messwerte, Texte); der
  /// Analysenator behält die zuletzt gewählte Bauweise.
  void selectDisplay(Display display) {
    _display.add(display);
    if (display is ImageDisplay &&
        (_designs.valueOrNull?.any((d) => d.id == display.shapeId) ?? false)) {
      _selectedId.add(display.shapeId);
    }
  }

  void updateParams(Params Function(Params) change) =>
      _params.add(change(_params.value));

  void dispose() {
    for (final c in _connections) {
      c.cancel();
    }
    _designs.close();
    _selectedId.close();
    _params.close();
    _display.close();
  }
}
