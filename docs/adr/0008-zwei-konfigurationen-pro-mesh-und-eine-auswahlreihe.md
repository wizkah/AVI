# 0008 – Zwei Konfigurationen pro Mesh, eine Auswahlreihe

Status: akzeptiert (2026-12-19), Übergangsweg ergänzt durch ADR 0009; ersetzt in ADR 0007 die Morph-Mechanik (`blendToSphere`)

**Kontext.** (1) Das radiale Verrunden eines Sterns lieferte eine ungleichmäßige, bucklige Kugel. Gewünscht: das Mesh bildet zuerst einen perfekten Stern ab und später eine echte Kugel. (2) Es gab zwei Auswahlreihen (Bauweise und Darstellung); die obere war nutzlos.

**Entscheidung.**
- Ein `SceneObject` hat zwei Konfigurationen desselben Eckenbestands: `mesh` (exakte Form, ebene Flächen) und `roundMesh` (Kugel). Das Objekt wandert Ecke für Ecke (lineare Überblendung der Positionen); der Faktor kommt aus `roundnessAt`.
- Beide Konfigurationen entstehen aus denselben Basisdreiecken (beim Stern: 24 Spitzenflächen der Stella octangula): `mesh` durch ebenes Teilen, `roundMesh` durch geodätisches Teilen der auf die Kugel projizierten Basisdreiecke (Mittelpunkte werden normalisiert). Topologie und Reihenfolge sind identisch; die Kugel hat ähnlich große Dreiecke (Verhältnis größtes zu kleinstem unter 3, per Test gesichert). Laplace-Glättung wurde probiert und verworfen (quetscht Dreiecke an Knoten hoher Valenz).
- Objekte ohne eigene Kugelkonfiguration (Gurke, Folienknäuel) projizieren ihr Mesh radial auf die Kugel.
- Gezeichnet wird je Objekt mit einem `drawVertices`-Aufruf (Farben pro Ecke, flach schattiert), nicht mehr pro Dreieck.
- Es gibt nur eine Auswahlreihe (vier Abbildungen plus Vril-Analysenator). Eine Abbildung wählt zugleich die gleichnamige Bauweise (Kennungen sind identisch); der Analysenator behält die zuletzt gewählte Bauweise. Name, Untertitel und Legende stehen unter der Reihe.

**Konsequenzen.** Mehr Dreiecke (Stern: 1536, kleine Sterne je 384), bezahlbar durch gebündeltes Zeichnen. Abbildung und Bauweise sind jetzt gekoppelt: Eine Bauweise ohne Abbildung braucht einen Katalogeintrag mit gleicher Kennung.
