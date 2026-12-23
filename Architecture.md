# Architecture

**AVI – Acroamatic Vril Impostator**: ein Esoterik-Brett-Simulator, der sich nicht ernst nimmt.
Ein Brett wird aus Schichten (Dinkel, Eisenwolle, Spaghetti, Kupfer …) gebaut, ein Mond-/Glaubens-/Skeptiker-Modell
erzeugt daraus Pseudo-Messwerte (Orgon-Fluss, Vril-Resonanz, Schwurbel-Index).

## Überblick

```
┌──────────────────────── Qt Quick (gui) ────────────────────────────────┐
│ qml ──► presentation (ViewModel) ──► domain (Typen, Gateway-Port)       │
│  │ krelantis::ui          scene (Figuren)    ▲                          │
│                                      data/RustGateway (Adapter)         │
└───────────────────────────────────────┬────────────────────────────────┘
                                        │ C-Schnittstelle
┌───────────────────────────────────────▼────────────────────────────────┐
│ backend/avi_ffi: nur Mapping auf JSON                                   │
└───────────────────────────────────────┬────────────────────────────────┘
┌───────────────────────────────────────▼────────────────────────────────┐
│ backend/avi_core (reines Rust)                                          │
│ infrastructure: StaticCatalog, XorShift, DriftingSensor                 │
│ application:    Ports, Use Cases, Simulation                            │
│ domain:         Material, Design, Params, Telemetry, physics, environment│
└─────────────────────────────────────────────────────────────────────────┘
```

## Verzeichnisse
| Pfad | Inhalt |
|---|---|
| `backend/avi_core` | Fachkern, `cargo test` |
| `backend/avi_ffi` | C-Schnittstelle (`avi_ffi.h`, statische Bibliothek) |
| `gui/src` | Composition Root, `domain`, `data`, `presentation`, `scene` |
| `gui/qml` | Oberfläche |
| `gui/tests` | Qt-Tests für Szene, ViewModel, Oberfläche |
| `gui/web` | Hülle der PWA: Seite, Manifest, Service Worker, Gerätesensoren |
| `backend/avi_server` | HTTPS-Server der Desktop-App für die PWA: Zertifikate, Auslieferung, QR-Muster |
| `docs/adr` | Architecture Decision Records |

## Datenfluss (Telemetrie)
1. Das ViewModel startet je Bauweise eine Simulation über das `SimulationGateway`.
2. Alle 50 ms ruft es `step` mit der Abstimmfrequenz; Rust liest den Sensor, rechnet und liefert Telemetrie samt Messwerten, Wellenform und Spektrum.
3. QML zeigt die Werte an. Von der Oberfläche fließt nur die Abstimmfrequenz in die Simulation.

## Bauen
`gui/build.sh` baut, testet und legt die App in `gui/dist` ab. Voraussetzungen: Qt ≥ 6.8 (mit Shader Tools), CMake, Ninja, Rust.

`gui/package-web.ps1` baut die PWA nach `gui/dist-web`. Zusätzlich nötig: das Qt-Kit `wasm_singlethread`, die dazu passende emsdk und Rust 1.86.0 mit dem Ziel `wasm32-unknown-emscripten`.

## Pseudo-Physik (domain/physics.rs, alles reine Operationen)
- **Stapel-Score:** Wechsel zwischen organischer und metallischer Schicht, gewichtet nach Dicke (Orgon-Prinzip).
- **Mondfaktor:** Kosinus über die Mondphase, Vollmond = 1.
- **Störfaktor:** Skeptiker (−80 %) und WLAN (−30 %).
- **Vril-Resonanz:** Stapel × mittlere Material-Affinität × Mond × Glaube × Störfaktor.
- **Schwurbel-Index:** Intention, Design-Mystik, Resonanz.
- **Abstimmung und Signale** (domain/signal.rs): Die Frequenz bestimmt, wie stark die Messgeräte ansprechen; dazu Zeigerpendeln, Wellenform und Spektrum.
- **Urteil:** Textstufen inkl. „Placebo-Kollaps“ (viel Glaube + viel Skeptiker).

## Bauweisen (Katalog)
1. Möbius-Spaghetti-Spule
2. Hildegard'scher Orgon-Akkumulator

Neue Bauweisen = neuer Eintrag im Katalog.

## Zielplattformen
macOS, Windows und Web als PWA (ADR 0019), veröffentlicht auf GitHub Pages (ADR 0021). Android ist offen.
