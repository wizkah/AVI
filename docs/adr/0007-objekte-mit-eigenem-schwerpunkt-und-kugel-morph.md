# 0007 – Objekte mit eigenem Schwerpunkt, Morphen als Stern-Kugel-Zyklus

Status: teilweise ersetzt durch ADR 0008 (Morph-Mechanik); ersetzt in ADR 0006 das Morphing zwischen Abbildungen und das Einzelmesh-Modell

**Kontext.** Rückmeldung zu ADR 0006: (1) Jedes Objekt soll sich um den eigenen Schwerpunkt bewegen (fünf Sterne = fünf Schwerpunkte). (2) Die 3D-Sterne waren keine Sterne. (3) Morphen heißt nicht Wechsel zu einer anderen Abbildung, sondern Formwandel innerhalb des Objekts: Spitzen fallen nach innen, das Objekt wird kugelrund, die Spitzen wachsen wieder heraus.

**Entscheidung.**
- Eine Abbildung ist eine Liste von `SceneObject`: jeweils eigenes `TriMesh` mit Flächenschwerpunkt im Ursprung, eigener Ankerpunkt, Radius und eigene `ObjectMotion` (Eulerraten, Driftphasen, Morphphase). Gedreht wird jedes Objekt um den eigenen Ursprung.
- Der Hildegard-Stern ist eine Stella octangula (Oktaeder mit acht Tetraederspitzen auf den Würfelecken, Flächen der Spitzen eben). Ruhelage: Blick entlang der dreizähligen Achse, in 2D erscheint ein Hexagramm.
- Morphen = `blendToSphere`: jede Ecke wird radial auf den mittleren Objektradius gezogen (Faktor `roundnessAt(t, phase)`, 0 = Form, 1 = Kugel). Die Funktion hängt nur von der Position ab, Flächen reißen nicht auf. Dafür werden Meshes vorher geteilt (`subdivided`, Flächen bleiben eben). Der Zyklus ist pro Objekt phasenversetzt. Alle Abbildungen nutzen dieselbe Regel (Pyramide, Gurke und Folienknäuel werden ebenfalls kugelrund).

**Konsequenzen.** Mehr Dreiecke pro Bild (rund 600 bis 2000), wegen Painter-Algorithmus je Objekt sortiert, nicht objektübergreifend (Objekte überlappen nicht). Das Aufüllen auf gleiche Dreieckszahl und das Überblenden zwischen Abbildungen entfallen.
