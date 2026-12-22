# 0015 – Menü-Button, VU-Meter, Kompass und echter Mond

Datum: 2026-12-20 · Status: angenommen (ändert 0012 und 0014)

## Entscheidung
- Bei den Figuren öffnet Antippen nicht mehr das Menü. Ein Klick irgendwohin zeigt einen Menü-Button, ein Klick daneben versteckt ihn, der Button öffnet das Menü. Beim Analysenator ist der Button immer da.
- Die Schichtenzeichnung (`LayerStack`) und ihr Panel entfallen.
- Die Vril-Resonanz erscheint als Zeigerinstrument (`VuMeter`) mit nachschwingender Nadel.
- Die Raumsonde zeigt einen Kompass auf wahren Norden (`Compass`). Der Kurs des Geräts kommt aus dem Sensor: Die Drehrate pendelt um den Stillstand, der Kurs wandert, die Anzeige zittert leicht.
- Die Mondphase ist echt: Die Gateway-Schicht reicht die Systemzeit beim Start in den Kern (`unix_ms`, Zeit bleibt injiziert); der Mond läuft in Echtzeit weiter (mittlerer Mondmonat, Abweichung unter einem Tag). Die Anzeige zittert um ±0,002.
- Alle zum Violett-Thema passenden `krelantis::ui`-Effekte sind aktiv: Glas samt Dispersion, Parallaxe (Mauszeiger), Event- und Dauer-Abtastlinie, Interferenz, Tiefenstaffelung und Material; bei einem neuen Urteil löst das Panel einen Signaleffekt aus.

## Folgen
Die Resonanz hängt jetzt von der echten Mondphase ab. `avi_simulation_start` erhält einen dritten Parameter.
