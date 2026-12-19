# 0009 – Spitzen fallen radial nach innen, Formwandel im Gleichtakt

Status: akzeptiert (2026-12-19); ergänzt ADR 0008 (Übergangsweg) und ADR 0007 (Morphphase)

**Kontext.** Die geradlinige Überblendung von Stern- zu Kugelposition ließ die Spitzen nicht sichtbar nach innen fallen (der Übergang wirkte wie Aufblähen). Außerdem verrundeten die Objekte versetzt; gewünscht ist ein gemeinsamer Formzustand, nur Bewegung und Drehung bleiben je Objekt eigen.

**Entscheidung.**
- Pro Ecke drei Positionen: `mesh` (Form), `radialMesh` (dieselbe Ecke auf demselben Strahl, aber auf der Kugel) und `roundMesh` (gleichmäßiger Kugelplatz). `morphPosition(form, radial, sphere, m)` fällt zuerst radial (Spitzen sinken, Täler steigen, m 0 bis 0,8) und gleitet erst am Ende (m ab 0,7) tangential auf den gleichmäßigen Platz.
- `roundnessAt(t)` ist eine Funktion der Zeit allein, ohne Phase je Objekt: alle Objekte sind gleichzeitig Stern, rund oder dazwischen. `ObjectMotion.morphPhase` entfällt.

**Konsequenzen.** Zwei zusätzliche Positionsvektoren je Ecke im Speicher (Mesh wird einmal berechnet). Für Objekte ohne eigene Kugelkonfiguration (Gurke, Folie) sind `radialMesh` und `roundMesh` gleich.

## Nachtrag 0.5.2
Radial nur bis zur Kugelfläche wirkte wie Schrumpfen. Die Spitzen tauchen jetzt in der ersten Hälfte unter die Kugelfläche (Radius ×(1−0,6·Spitzenanteil)), heben sich in der zweiten auf R, danach gleiten die Ecken tangential an ihren Platz.
