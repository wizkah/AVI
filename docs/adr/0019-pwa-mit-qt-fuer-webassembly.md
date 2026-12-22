# 0019 – PWA mit Qt für WebAssembly

Datum: 2026-12-21 · Status: angenommen (ergänzt 0013 und 0017)

## Kontext
AVI soll als installierbare Web-App laufen und dort den Kompass des Geräts nutzen, falls einer da ist.

## Entscheidung
- Kein zweites Frontend: dieselbe Qt-Quick-App samt krelantis::ui wird mit Qt für WebAssembly (einfädig) gebaut, der Rust-Kern für `wasm32-unknown-emscripten`.
- `gui/web` ist nur die Hülle: Seite, Manifest, Service Worker (legt alles für den Start ohne Netz ab) und `sensors.js`.
- Kompass und Standort liefert der Browser; der Adapter hinter `DeviceSensors` liest sie. Ohne Sensor oder Freigabe gilt, was in 0017 steht.
- iOS gibt den Kompass nur aus einer Berührung heraus frei; die Seite fragt darum beim ersten Antippen nach Kompass und Standort.
- Rust 1.86.0 für den WASM-Build: neuere Versionen erzeugen Code, den die zu Qt 6.8 passende emsdk 3.1.56 nicht linkt.

## Folgen
- Der Download ist groß (`avi.wasm` rund 21 MB unkomprimiert); der Server sollte komprimieren.
- Die Effekte von krelantis::ui brauchen unter WebGL deren GLSL-300es-Varianten (dortiger ADR 016); mit älterem Stand der Bibliothek fehlen Raster, Glühen, Schweif und Panel-CRT im Browser.
- Außerhalb von `localhost` braucht die PWA HTTPS, sonst gibt es weder Installation noch Sensoren.
- Der Standort bleibt auch hier auf dem Gerät.
