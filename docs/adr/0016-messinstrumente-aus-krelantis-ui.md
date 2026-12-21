# 0016 – Messinstrumente aus krelantis::ui, Windows-Paket

Datum: 2026-12-21 · Status: angenommen (ändert 0015)

## Kontext
Die eigenen Controls für VU-Meter, Kompass, Verlauf und Messwerte passten gestalterisch nicht zu Krelantis. `krelantis::ui` bietet dafür inzwischen Instrumente.

## Entscheidung
- Der Analysenator nutzt `UiVuMeter`, `UiCompass`, `UiChart` und `UiReadout`. Die lokalen Controls `VuMeter`, `Compass`, `Sparkline`, `Reading` und `SegmentMeter` entfallen.
- Warnschwelle bei 85 % für Intention, Skeptiker und WLAN-Smog; die Mondphase hat keine.
- AVI baut auch unter Windows: fehlende Systembibliotheken sind gelinkt, `gui/package-windows.ps1` legt die App samt Qt-Laufzeit in `gui/dist` ab.

## Folgen
Gestaltung und Verhalten der Instrumente werden in `krelantis::ui` gepflegt. Unter Windows gelten die Schriften der Bibliothek, unter macOS weiter die des Systems. Der Stand mit den neuen Instrumenten ist unter macOS noch nicht gebaut.
