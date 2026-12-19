# 0002 – Zustand in Rust, Takt in Dart

Status: ersetzt durch [0013](0013-qt-quick-mit-krelantis-ui.md) (2026-12-20)

**Kontext.** Telemetrie ist ein zeitlicher Verlauf. Rust könnte per `StreamSink` pushen oder Dart zieht per Aufruf.

**Entscheidung.** Rust hält den Simulationszustand (`SimulationHandle`), Dart ruft per Rx-Timer `step(dt_ms)` auf. Zeit kommt von außen, Zufall wird injiziert.

**Konsequenzen.** Deterministisch testbar, kein Thread-/Sink-Management in Rust, einfacher Web-Pfad. Etwas mehr FFI-Aufrufe (10/s, vernachlässigbar).
