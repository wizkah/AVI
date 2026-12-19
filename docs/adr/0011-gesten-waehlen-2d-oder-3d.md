# 0011 – Die Geste wählt 2D oder 3D, alle Objekte bewegen sich

Datum: 2026-12-19 · Status: angenommen (ändert 0010)

## Kontext
Alle Objekte sollen auf Berührung reagieren, ferne langsamer. Ob flach oder räumlich bewegt wird, soll aus der Bewegung folgen.

## Entscheidung
- Der Schalter 2D/3D entfällt; gezeichnet wird immer perspektivisch.
- `Stroke` liest die Bahn: gerade = Kippen im Raum, kreisend = Drehen in der Ebene.
- Alle Objekte drehen um den eigenen Schwerpunkt, Tempo `max(0,15; 1/(1+(Abstand/Reichweite)²))`. Treffertest entfällt.
- Der Formwandel hat eine eigene Kurve (`pulseRoundness`, 15 s): sofort fallen, sanft zurück.

## Nachtrag 0.8.0
Beim Loslassen läuft die Bewegung mit der Fingergeschwindigkeit (höchstens 1500 px/s) weiter und klingt exponentiell ab (1,2 s). Aufsetzen hält an, ohne zu verwandeln.

## Nachtrag 0.8.1
Der Drehsinn in der Ebene wird je Objekt aus dem Drehmoment (Hebelarm Schwerpunkt→Finger × Bewegung) bestimmt, nicht mehr global aus dem Umlaufsinn.

## Folgen
Die Erkennung braucht die ersten Wegstücke; ein Kreis beginnt kurz als Kippen. Sehr weite Kreise (Radius über ~140 px) gelten als Streichen.
