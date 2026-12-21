# Memory (für spätere Sessions)

- Projektname: **AVI = Acroamatic Vril Impostator**. Ton: albern, nimmt sich nicht ernst; Vorschläge für Blödsinn willkommen.
- Sprache: Doku und UI auf Deutsch, Code-Bezeichner Englisch (Fachbegriffe wie Orgon/Vril bleiben).
- Pfad: `/Volumes/ABxStick/src/AVI` (Volume muss gemountet sein). Lokal gebaute Apps nur über `forge` installieren (`forge guide` lesen), Apps-Root `/Volumes/ABxStick/krelantis.apps`.
- Regeln in `Rules.md` und `Architecture.md` sind fix; Änderungen nur per ADR.
- Ideen-Backlog: weitere Bauweisen (Mobius-Spaghetti-Spule, Kristall-Fondue), Aura-Sound, „Skeptiker-Modus“ mit Zufallsbesuch, Export der Messprotokolle als „Peer Review“.
- Nutzer-Feedback (Szene): jedes Objekt bewegt sich um den EIGENEN Schwerpunkt (5 Sterne = 5 Schwerpunkte); 3D-Sterne müssen echte Sterne sein (Tetraederstern); Morphen = Stern→Kugel→Stern im selben Objekt (Spitzen fallen nach innen), NICHT Wechsel zur nächsten Abbildung und kein Heranzoomen.
- Nutzer-Feedback (UI/Morph): nur EINE Auswahlreihe (Abbildungen + Analysenator, Abbildung wählt Bauweise mit); Stern-Mesh = erst perfekter Stern, später perfekte Kugel (zwei Konfigurationen derselben Ecken, ADR 0008), kein radiales „Verbiegen“.
- Nutzer-Feedback (Morph): Spitzen müssen sichtbar nach innen FALLEN (radial), alle Objekte formsynchron (kein Phasenversatz); nur Bewegung/Drehung je Objekt eigen (ADR 0009).
- Bedienung seit 0.6.0 (ADR 0010): Antippen = Auswahlmenü, Formwandel läuft von selbst (ADR 0012), Ziehen bewegt alle (ADR 0011: Streichen = 3D, Kreisen = 2D, ferne langsamer). Ziel Touchscreen, am Mac per Maus.
- Toolchain (2026-12-20): Qt 6.12.1 (Homebrew), CMake, Ninja, Rust 1.99.1. Bauen und testen: `gui/build.sh`; Screenshots: `AVI_SHOTS=<Ordner> ctest --test-dir gui/build`.
- Windows (2026-12-21): Qt 6.8.3 MSVC 2022 unter `D:\tools\Qt`; `gui/package-windows.ps1 -Qt <Kit>` baut, testet (unsichtbar) und legt die App in `gui/dist` ab. Danach mit `forge` installieren (Slug `avi`).
- krelantis::ui: Nachbar-Checkout `../krelantis-workspace/krelantis.ui`, sonst der Stand aus `gui/CMakeLists.txt`. Instrumente kommen aus der Bibliothek. `UiMenu` warnt wegen `Window.height` am Popup (in `DisplayMenu.qml` umgangen).
- Die Tests können kein Fenster aktivieren (macOS), Tastenkürzel (K, Leertaste) sind daher nicht automatisch geprüft.
- Optik-Wunsch (Nutzer): Hildegard-Brett = nur graue Tetraedersterne (1 groß mittig, 4 klein in den Ecken), KEIN Holzrahmen, KEINE Glasscheibe.
- Wunsch (Nutzer): Figuren mit Effekten wie die übrige GUI, mit Option auf klare Darstellung; Analysenator ohne Slider, nur fiktiv gemessene Werte.
- Szene: `gui/src/scene`; neue Abbildung = Eintrag in `shapeCatalog`.
- Mesh-Falle: Laplace-Glättung auf der Kugel quetscht Dreiecke an hoher Valenz; geodätisches Teilen der projizierten Basisdreiecke funktioniert.
- Seit 0.11.0 (ADR 0015): Menü bei Figuren nur über Button (Klick irgendwohin zeigt ihn, Klick daneben versteckt ihn), Mond echt aus Systemzeit, Kompass/VU-Meter im Analysenator.
