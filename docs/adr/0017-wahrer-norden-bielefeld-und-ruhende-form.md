# 0017 – Wahrer Norden ist Bielefeld, Doppelklick setzt zurück, Form ruht

Datum: 2026-12-21 · Status: angenommen (ändert 0012 und 0015)

## Entscheidung
- Der Formwandel zur Kugel ruht vorerst (`morphEnabled`); Code und Zweitformen bleiben erhalten.
- Ein Doppelklick ins Bild dreht alle Objekte binnen 2 s weich in den Ausgangszustand zurück. Er zählt nicht als Antippen.
- Der Menü-Button bleibt stehen, wenn das Menü aufgeht, und auch nach der Auswahl.
- Der Kompass zeigt mit „wahrer Norden“ nach Bielefeld (Anfangskurs auf dem Großkreis vom Gerätestandort), mit leichter Variation von höchstens ±3° plus Zittern. Ohne Standort gilt die feste Peilung 127°; ohne Kompass gilt das Gerät als nach Norden gerichtet.
- Kompass und Standort liest der Port `DeviceSensors` (Windows: WinRT), die Rechnung liegt im Rust-Kern. Der frühere wandernde Kurs entfällt.

## Folgen
Die App fragt unter Windows den Standort ab. Er bleibt im Prozess und wird weder gespeichert noch verschickt. Andere Systeme liefern vorerst weder Kompass noch Standort.
