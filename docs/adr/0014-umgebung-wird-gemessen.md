# 0014 – Umgebungsgrößen werden gemessen, nicht eingestellt

Datum: 2026-12-20 · Status: angenommen (ändert 0012)

## Entscheidung
- Der Analysenator hat keine Regler. Mondphase, Intention, Skeptiker und WLAN-Smog sind Anzeigen fiktiv gemessener Werte mit Fantasie-Einheiten.
- Port `Sensor` in der Anwendungsschicht; `DriftingSensor` (Infrastruktur) liefert Werte aus injiziertem Rauschen und Takt: Ruhewerte mit gelegentlichen Ausbrüchen, der Mond im Zeitraffer (4 min je Zyklus).
- Die Telemetrie enthält die abgelesenen Werte.

## Folgen
Die Urteile („Placebo-Kollaps“, „WLAN-Smog“) treten von selbst ein; der Nutzer kann sie nicht herbeiführen.
