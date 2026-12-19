# Architecture

**AVI – Acroamatic Vril Impostator**: ein Esoterik-Brett-Simulator, der sich nicht ernst nimmt.
Ein Brett wird aus Schichten (Dinkel, Eisenwolle, Gouda, Essiggurke …) gebaut, ein Mond-/Glaubens-/Skeptiker-Modell
erzeugt daraus Pseudo-Messwerte (Orgon-Fluss, Vril-Resonanz, Schwurbel-Index).

## Überblick

```
┌──────────────────────── Flutter (avi_app/lib) ────────────────────────┐
│ presentation  ──►  domain (Entities, Gateway-Port, Use Cases)          │
│ (Widgets, rxdart ViewModel)         ▲                                  │
│                                data/RustSimulationGateway (Adapter)    │
└───────────────────────────────────────┬────────────────────────────────┘
                                        │ flutter_rust_bridge (FFI)
┌───────────────────────────────────────▼────────────────────────────────┐
│ avi_app/rust  (avi_bridge): DTOs + SimulationHandle, nur Mapping        │
└───────────────────────────────────────┬────────────────────────────────┘
                                        │
┌───────────────────────────────────────▼────────────────────────────────┐
│ backend/avi_core (reines Rust)                                         │
│ infrastructure: StaticCatalog, XorShift                                │
│ application:    Ports, Use Cases, Simulation                           │
│ domain:         Material, Design, Params, Telemetry, physics (pure)    │
└────────────────────────────────────────────────────────────────────────┘
```

## Verzeichnisse
| Pfad | Inhalt |
|---|---|
| `backend/avi_core` | Fachkern, `cargo test` ohne Flutter |
| `avi_app/rust` | Bridge-Crate (cdylib), hängt von `avi_core` ab |
| `avi_app/lib/domain` | Entities, `SimulationGateway`, Use Cases |
| `avi_app/lib/data` | Gateway-Implementierung über generierte FRB-Bindings |
| `avi_app/lib/presentation` | ViewModel (rxdart), Seiten, Painter |
| `avi_app/lib/src/rust` | **generiert** (nicht von Hand ändern) |
| `docs/adr` | Architecture Decision Records |

## Datenfluss (Telemetrie)
1. Das ViewModel hält `BehaviorSubject<Params>` und die gewählte Bauweise.
2. `selected id` → `switchMap` → `RunSimulation` → `SimulationGateway.run(id, params$)`.
3. Der Adapter startet in Rust ein `SimulationHandle`, schiebt Param-Änderungen hinein und ruft alle 100 ms `step(dt)`.
4. Rust liefert `Telemetry` (Smoothing + Rauschen + Urteil); die Widgets rendern per `StreamBuilder`.
Zustand liegt in Rust; Dart steuert nur den Takt. Das hält das Backend deterministisch testbar.

## Pseudo-Physik (domain/physics.rs, alles reine Operationen)
- **Stapel-Score:** Wechsel zwischen organischer und metallischer Schicht, gewichtet nach Dicke (Orgon-Prinzip).
- **Mondfaktor:** Kosinus über die Mondphase, Vollmond = 1.
- **Störfaktor:** Skeptiker (−80 %) und WLAN (−30 %).
- **Vril-Resonanz:** Stapel × mittlere Material-Affinität × Mond × Glaube × Störfaktor.
- **Schwurbel-Index:** Intention, Design-Mystik, Resonanz.
- **Urteil:** Textstufen inkl. „Placebo-Kollaps“ (viel Glaube + viel Skeptiker).

## Bauweisen (Katalog)
1. Hildegard'scher Orgon-Akkumulator
2. Gouda-Pyramiden-Resonator
3. Tesla-Gurken-Spule
4. Quanten-Zinnfolienhut-Matrix

Neue Bauweisen = neuer Eintrag im Katalog.

## Zielplattformen
Entwicklung: macOS. Später: Android (cargokit baut Rust mit), Web (flutter_rust_bridge WASM, siehe ADR-0003).
