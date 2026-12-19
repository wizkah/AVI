# 0010 – Ruhende Figur, die auf Berührung reagiert

Datum: 2026-12-19 · Status: angenommen (ersetzt den Morph-Schalter aus 0006–0009)

## Kontext
Die Figur soll zunächst ruhen und später auf Touchscreens auf Berührung reagieren (am Mac per Maus).

## Entscheidung
- Start ohne Eigenbewegung; „Läuft“ schaltet sie ein.
- Antippen: ein Formwandel (Stern → Kugel → Stern, 16 s) für alle Objekte im Gleichtakt. Schalter „Morphen“ entfällt.
- Ziehen: auf einem Objekt dreht nur dieses, daneben alle, jeweils um den eigenen Schwerpunkt. 3D: Oberfläche folgt dem Finger; 2D: Drehung in der Ebene.
- Berührungszustand in `SceneInteraction` (ohne Widgets testbar), Gestenerkennung in `TouchSurface`, Treffertest in `objectAt`.

## Folgen
Auf der Bildfläche lässt sich die Seite nicht scrollen. Die Winkelanzeige ist einem Bedienhinweis gewichen. Nur ein Finger wird ausgewertet.
