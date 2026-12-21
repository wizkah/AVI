# Architecture

**AVI – Acroamatic Vril Impostator**: ein Esoterik-Brett-Simulator, der sich nicht ernst nimmt.
Ein Brett wird aus Schichten (Dinkel, Eisenwolle, Gouda, Essiggurke …) gebaut, ein Mond-/Glaubens-/Skeptiker-Modell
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
| `docs/adr` | Architecture Decision Records |

## Datenfluss (Telemetrie)
1. Das ViewModel startet je Bauweise eine Simulation über das `SimulationGateway`.
2. Alle 100 ms ruft es `step`; Rust liest den Sensor, rechnet und liefert Telemetrie samt Messwerten.
3. QML zeigt die Werte an. Nichts fließt von der Oberfläche in die Simulation zurück.

## Bauen
`gui/build.sh` baut, testet und legt die App in `gui/dist` ab. Voraussetzungen: Qt ≥ 6.8 (mit Shader Tools), CMake, Ninja, Rust.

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
5. Möbius-Spaghetti-Spule

Neue Bauweisen = neuer Eintrag im Katalog.

## Zielplattformen
macOS. Android und Web sind offen (ADR 0013).
