# 0022 – Klare Sicht als eigener Button, Seitenränder folgen der App

Datum: 2026-12-22 · Status: angenommen (ergänzt 0015 und 0019)

## Kontext
„Klare Sicht“ lag im Menü. Auf dem iPhone blieb um die Dynamic Island ein Rand, der nicht zum Bild passte.

## Entscheidung
- „Klare Sicht“ ist ein Button oben rechts. Er erscheint nur bei den Figuren, zusammen mit dem Menü-Button.
- Die App meldet der Webseite ihre Hintergrundfarbe; die Seite färbt Ränder und `theme-color` danach.
- Die PWA nutzt unter iOS `black-translucent`, damit die Seite bis unter die Statusleiste reicht.

## Folgen
- Die Schrift der iOS-Statusleiste ist damit immer weiß und auf dem hellen Grund der klaren Sicht schwach lesbar.
