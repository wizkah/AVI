# 0013 – Qt-Quick-GUI mit krelantis::ui

Datum: 2026-12-20 · Status: angenommen (ersetzt 0001, 0002, 0004; 0003 gegenstandslos)

## Kontext
Die GUI soll krelantis::ui nutzen, eine Qt-Quick-Bibliothek. Flutter kann sie nicht einbinden.

## Entscheidung
- Das Flutter-Frontend samt Bridge entfällt. `gui/` ist eine Qt-Quick-App (C++20, QML).
- Der Rust-Kern bleibt. `backend/avi_ffi` bildet ihn als statische Bibliothek auf eine kleine C-Schnittstelle ab (JSON-Zeichenketten, nur Mapping).
- Zustand liegt in Rust, der Takt (100 ms) kommt aus dem ViewModel. Statt rxdart: Qt-Properties und Signale.
- krelantis::ui wird aus dem Nachbar-Checkout gebaut, sonst in festem Stand von GitHub geholt; das QML-Modul liegt im App-Bundle.
- Figuren liegen im CRT-Signal (`UiSignalSurface`) über Raster und Szenenlicht. „Klare Sicht“ (Menü oder K, wird gemerkt) zeigt sie pur auf hellem Grund. Der Analysenator behält die Effekte.

## Folgen
- Die Qt-Laufzeit wird nicht mitgeliefert; die App braucht das installierte Qt (macOS: Homebrew).
- Android, iOS und Web sind vorerst nicht gebaut.
- Die Szene (ADR 0006–0012) ist nach C++ portiert und zeichnet über den Qt-Szenegraph.
