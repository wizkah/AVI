# 0006 – Animierte Szene aus Dreiecksmeshes (2D, 3D, Morphing)

Status: teilweise ersetzt durch ADR 0007 (Morphing und Objektmodell), 2026-12-19

**Kontext.** Die Abbildungen sollen animiert werden: in 2D drehen, wandern und in andere Figuren morphen; in 3D zusätzlich beliebige Eulerdrehungen um den eigenen Schwerpunkt. Eine Auswahl soll zwischen den Abbildungen und dem Vril-Analysenator wechseln.

**Entscheidung.**
- Jede Abbildung ist ein `TriMesh` (farbige Dreiecke im Raum). Alle Meshes werden normiert (Schwerpunkt im Ursprung, Radius 1), räumlich sortiert und mit unsichtbaren Dreiecken auf gleiche Anzahl aufgefüllt, damit Morphing ein reines Interpolieren Dreieck für Dreieck ist.
- 2D und 3D teilen dieselbe Geometrie. 2D = orthografisch, nur Drehung um die Bildschirmnormale, Wandern, Pulsieren. 3D = Perspektive, Eulerwinkel (Gier, Nick, Roll) mit unterschiedlichen Raten. Beleuchtung pro Fläche (Licht links oben), Tiefensortierung (Painter-Algorithmus).
- Zeit ist ein Wert (`ValueNotifier`, vom Ticker gespeist, Tempo und Pause skalieren ihn); `poseAt` und `morphAt` sind reine Funktionen der Zeit (IOSP/IODA).
- Einstellungen (`SceneSettings`) und Auswahl (`Display`: Abbildung oder Analysenator) liegen als `BehaviorSubject` im ViewModel.
- Die Geometrie ist reine Darstellung und liegt in `presentation/scene`, nicht im Rust-Kern.

**Konsequenzen.** Neue Abbildung = ein Eintrag im `shapeCatalog` (Dreiecke plus Ruhelage). Reichweite der Szene begrenzt durch Painter-Algorithmus (keine exakte Durchdringung). Der Katalog ist unabhängig von den Bauweisen im Rust-Kern; die Aura folgt der Telemetrie der gewählten Bauweise.
