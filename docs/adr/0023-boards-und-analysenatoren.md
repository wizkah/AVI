# 0023 – Menü nach Boards und Analysenatoren, Auswahl in der Kopfzeile

Datum: 2026-12-23 · Status: angenommen (ändert 0012, 0015 und 0022)

## Kontext
Das Menü mischte Boards und Analysenator in einer Liste. „Klare Sicht“ sah aus wie ein gewöhnlicher Button. Der Kompass stand als Nebensache in der Raumsonde.

## Entscheidung
- Das Menü kennt „Boards“ und „Analysenatoren“, dazu Server, Hinweis und FAQ wie bisher. Jeder der beiden Punkte führt zur zuletzt gewählten Ansicht.
- Die Auswahl steht in der Kopfzeile: Möbius-Spaghetti oder Hildegard-Sterne, beziehungsweise Vril-Analysenator oder Wahrer-Norden-Kompass. Wird es eng, rückt sie in eine zweite Zeile.
- Der Kompass ist ein eigener Analysenator und nimmt die Raumsonde mit; der Vril-Analysenator zeigt nur die berechneten Werte.
- „Klare Sicht“ ist ein `UiToggleButton`. Die Komponente entsteht in krelantis::ui, nicht in AVI.

## Folgen
Bei den Boards erscheint die Kopfzeile wie bisher erst nach einem Klick in die Figur.
