# Sicherheit

Unterstützt wird der aktuelle Stand von `main`.

## Lücken melden

Bitte **nicht** öffentlich als Issue, sondern über GitHubs private Meldung: Reiter **Security** → **Report a vulnerability**.

Besonders relevant ist der Server der Desktop-App (ADR 0020): er erzeugt ein Stammzertifikat, dem andere Geräte vertrauen, und liefert Dateien ins lokale Netz.

Dies ist ein Hobbyprojekt einer einzelnen Person: eine erste Antwort kommt in der Regel innerhalb von 14 Tagen, ein Bug-Bounty gibt es nicht.
