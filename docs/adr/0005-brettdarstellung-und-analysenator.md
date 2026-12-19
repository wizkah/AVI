# 0005 – Brettdarstellung per Motiv-Registry, Schichtansicht als Vril-Analysenator

Status: akzeptiert (2026-12-19)

**Kontext.** Das Hildegard-Brett soll aussehen wie das Vorbild (graue Tetraedersterne, sonst nichts). Die bisherige Schichtansicht samt Messwerten soll erhalten bleiben.

**Entscheidung.** Die Darstellung eines Bretts ist ein `Motif` (Presentation, `widgets/board/motif.dart`), gewählt über `motifFor(designId)`; der `BoardPainter` zeichnet flachen Grund, Motiv und Aura. Die Schichtansicht mit Orgon-Fluss, Vril-Resonanz, Schwurbel-Index, Verlauf und Urteil bildet den **Vril-Analysenator** (`LayerStackPainter` und Anzeigen). Kein Rahmen, kein Glas.

**Konsequenzen.** Neue Bauweise = Katalogeintrag in Rust plus ein `Motif`. Domain und Backend bleiben unberührt (reine Darstellung).

**Nachtrag (2026-12-19).** Abbildung und Analysenator werden nicht gleichzeitig gezeigt, sondern per Umschalter (`BoardView` im ViewModel; Standard: Abbildung).
