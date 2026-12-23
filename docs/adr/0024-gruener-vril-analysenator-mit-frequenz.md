# 0024 – Grüner Vril-Analysenator mit Frequenz, Wellenform und Spektrum

Datum: 2026-12-23 · Status: angenommen (ändert 0014 und 0016)

## Kontext
Der Vril-Analysenator soll sich vom übrigen Violett abheben und wie der Signal-Monitor des Spectral UI Laboratory aussehen, samt Frequenzanzeige mit Rauf- und Runter-Knöpfen.

## Entscheidung
- Der Vril-Analysenator nutzt die Farbfamilie Grün, alles andere bleibt violett.
- Die Balkenanzeigen stehen beisammen. Neben dem VU-Meter steht die Abstimmfrequenz (1 bis 30 Hz, Raste 0,05, Start 7,83).
- Wellenform und Spektrum ersetzen den Verlauf der Vril-Resonanz. Die Anzeigen `UiWaveform` und `UiSpectrum` entstehen in krelantis::ui.
- Die Signale berechnet der Rust-Kern aus Zeit, Frequenz und Resonanz. Die Frequenz ist die einzige Größe, die von der Oberfläche in die Simulation fließt; die Messwerte ändert sie nicht.
- Der Takt ist 50 ms statt 100 ms, damit die Signale flüssig wirken.

## Folgen
Eine dritte Ansicht für die Balkenanzeigen ist nicht nötig; auf schmalen Bildschirmen wird gescrollt.
