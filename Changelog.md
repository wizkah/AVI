# Changelog

Format: neueste Einträge oben, Gruppen *Hinzugefügt / Geändert / Behoben*.

## [Unveröffentlicht]

### Geändert

- Mehr Pointen in der FAQ und klarere Verwendung von „SIE“.
- Der **Vril-Analysenator** ist grün, mit Frequenzanzeige samt Knöpfen neben dem VU-Meter; die Balkenanzeigen stehen beisammen (ADR 0024).
- **Wellenform und Spektrum** ersetzen den Verlauf der Vril-Resonanz.
- Die **Frequenz** (Start 873,14 Hz) wirkt deutlich auf alle Messgeräte; die Zeiger pendeln lebendig (ADR 0025).
- „**Acquire Signal**“ läuft in unregelmäßigen Abständen; der **Kompass** ist amber.
- Die grünen Anzeigen **leuchten deutlich länger nach**.
- Das Menü wählt zwischen **Boards** und **Analysenatoren**; die jeweilige Auswahl steht in der Kopfzeile (ADR 0023).
- **Klare Sicht** ist ein erkennbarer Toggle-Button (`UiToggleButton` aus krelantis::ui).
- Der **Wahrer-Norden-Kompass** ist ein eigener Analysenator neben dem Vril-Analysenator; die Raumsonde steht bei ihm.

## [0.19.0] – 2026-12-22
### Hinzugefügt
- **Splashscreen** mit dem drehenden Stern, auf dem Desktop und beim Laden der Web-App.
- Menüpunkt **Hinweis**, nur auf GitHub Pages: dies ist eine Demo zum Code im Repo.
### Geändert
- **Klare Sicht** ist ein eigener Button oben rechts statt eines Menüeintrags (ADR 0022).
### Behoben
- iPhone: die Ränder um die Dynamic Island haben die Farbe des Bildes.
- Programm-Icon unter Windows und macOS.

## [0.18.0] – 2026-12-22
### Hinzugefügt
- Freie Software unter **GPL-3.0-or-later**, mit Lizenzhinweisen in jeder Auslieferung und in der FAQ (ADR 0021).
- README, Beitrags- und Sicherheitsregeln; CI und Veröffentlichung der PWA auf GitHub Pages.

## [0.17.0] – 2026-12-22
### Hinzugefügt
- Menüpunkt **Server** (nur Desktop): liefert die PWA per HTTPS ins lokale Netz, mit QR-Codes für Zertifikat und Anwendung (ADR 0020).

## [0.16.0] – 2026-12-21
### Hinzugefügt
- **PWA**: dieselbe App im Browser, installierbar und ohne Netz startfähig (`gui/package-web.ps1`, ADR 0019).
- Kompass und Standort im Browser, falls das Gerät sie hat und freigibt.

## [0.15.0] – 2026-12-21
### Geändert
- Möbius-Spaghetti: eine große Spule in der Mitte und **vier kleine in den Ecken**, wie bei den Sternen.
### Entfernt
- Gouda-Pyramide, Gurken und Zinnfolie samt ihren Bauweisen und Baustoffen (ADR 0018).

## [0.14.0] – 2026-12-21
### Hinzugefügt
- Neue Figur und Bauweise **Möbius-Spaghetti-Spule**; sie erscheint beim Start (die Hildegard-Sterne bleiben im Menü).
- Neue Fragen in der FAQ.
### Geändert
- Der Name steht in der Oberfläche und im macOS-Bundle nur noch ausgeschrieben.

## [0.13.0] – 2026-12-21
### Hinzugefügt
- **Doppelklick** ins Bild dreht die Figuren in 2 s in den Ausgangszustand zurück.
- Kompass-Label **Wahrer Norden**; er zeigt nach **Bielefeld** (Systemkompass und Standort unter Windows, ohne Standort 127°; ADR 0017).
### Geändert
- Der Menü-Button bleibt beim offenen Menü stehen.
- Der Formwandel zur Kugel ruht vorerst.

## [0.12.0] – 2026-12-21
### Geändert
- Analysenator mit den Instrumenten aus **krelantis::ui**: VU-Meter, Kompass, Verlauf mit Zeitachse und Messwerte (ADR 0016).
### Hinzugefügt
- Windows-Build und Paket (`gui/package-windows.ps1`).
- **FAQ** als letzter Menüpunkt: Antworten auf alle Fragen, die SIE lieber nicht beantwortet sähen.

## [0.11.0] – 2026-12-20
### Geändert
- **Menü-Button** (ADR 0015): bei den Figuren erscheint er nach einem Klick irgendwohin und verschwindet bei einem Klick daneben; beim Analysenator ist er immer da.
- Vril-Resonanz als **VU-Meter**; die Mondphase ist **echt** (Kalender, Anzeige zittert leicht).
- Alle passenden krelantis::ui-Effekte aktiv (Glas, Dispersion, Parallaxe, Abtastlinie, Tiefe, Material).
### Hinzugefügt
- **Kompass** auf wahren Norden mit wandernder Gerätelage.
### Entfernt
- Das Panel mit der Schichtenzeichnung.
### Behoben
- Die Tests laufen ohne sichtbare Fenster (`QT_QPA_PLATFORM=offscreen`); beim Bauen startet die App nicht mehr.

## [0.10.0] – 2026-12-20
### Geändert
- GUI neu in Qt Quick mit **krelantis::ui**; das Flutter-Frontend entfällt (ADR 0013).
- Figuren mit Raster-, Licht- und CRT-Effekten.
- Analysenator: Regler ersetzt durch **gemessene Werte** (ADR 0014).
### Hinzugefügt
- **Klare Sicht** (Menü oder K) zeigt die Figuren ohne Effekte.

## [0.9.0] – 2026-12-20
### Geändert
- Beim Start ist **nur die Figur** zu sehen (ADR 0012).
- Die Form wandelt sich **von selbst** und schneller (4 s), ohne die eingedellten Zwischenzustände.
- **Antippen** öffnet das Auswahlmenü; Texte und Regler stehen beim Vril-Analysenator.
### Entfernt
- Titelleiste, Auswahlreihe, „Läuft“, Tempo, Bedienhinweis.

## [0.8.1] – 2026-12-19
### Behoben
- Beim Kreisen drehten alle Objekte im Umlaufsinn der Geste, auch die neben dem Kreis. Jetzt folgt jedes der Seite, an der der Finger vorbeistreicht.

## [0.8.0] – 2026-12-19
### Hinzugefügt
- **Schwung:** Nach dem Loslassen drehen die Objekte weiter und laufen aus; Antippen oder Anfassen hält sie an.

## [0.7.0] – 2026-12-19
### Geändert
- Nach dem Antippen fallen die Spitzen **sofort** ein (Verwandlung 15 s).
- Ziehen bewegt **alle** Objekte, ferne langsamer.
- Die Bewegung der Maus bestimmt 2D (kreisen) oder 3D (streichen); der 2D/3D-Schalter entfällt (ADR 0011).

## [0.6.0] – 2026-12-19
### Geändert
- Die Figur **ruht** beim Start; „Läuft“ schaltet die Eigenbewegung ein.
- Schalter „Morphen (Kugel)“ entfällt, die Winkelanzeige ist einem Bedienhinweis gewichen (ADR 0010).
### Hinzugefügt
- **Antippen** verwandelt alle Objekte einmal zur Kugel und zurück.
- **Ziehen** dreht das angefasste Objekt (neben den Objekten: alle).

## [0.5.3] – 2026-12-19
### Geändert
- Morph-Zyklus 20 s statt 10 s: je 7 s für Einfallen und Herauswachsen, je 2 s Halten.

## [0.5.2] – 2026-12-19
### Geändert
- Spitzen **tauchen sichtbar unter die Kugelfläche** (Stern wird zur Kuhle, Faktor 0,6 des Radius) und heben sich dann auf die Kugel; vorher schrumpften sie nur bis zur Kugelfläche und wirkten wie Abrunden.

## [0.5.1] – 2026-12-19
### Geändert
- Beim Verrunden fallen die Spitzen **radial nach innen** (Täler steigen), erst am Ende gleiten die Ecken auf ihren gleichmäßigen Kugelplatz (ADR 0009).
- Alle Objekte ändern ihre **Form im Gleichtakt**; Position und Drehung bleiben je Objekt individuell.

## [0.5.0] – 2026-12-19
### Geändert
- Nur noch **eine** Auswahlreihe: vier Abbildungen plus Vril-Analysenator. Eine Abbildung wählt zugleich die gleichnamige Bauweise (Messwerte, Texte); die obere Reihe entfällt.
- Sterne sind ein Mesh mit zwei Konfigurationen: erst ein **perfekter Tetraederstern** (ebene Flächen, keine Gitterlinien), später eine **gleichmäßige Kugel**; dazwischen wandern die Ecken (ADR 0008).
- Zeichnen je Objekt in einem Aufruf (`drawVertices`), dadurch flüssig trotz mehr Dreiecken.

## [0.4.0] – 2026-12-19
### Geändert
- Jedes Objekt (jeder Stern, jede Gurke, jedes Folienknäuel) bewegt und dreht sich um den **eigenen Schwerpunkt**, mit eigenen Euler-Raten (ADR 0007).
- Hildegard-Sterne sind echte **Tetraedersterne** (Stella octangula, 8 Spitzen); in 2D erscheinen sie als Hexagramm.
- **Morphen** ist jetzt ein Formwandel im Objekt: Spitzen fallen nach innen, das Objekt wird kugelrund, die Spitzen wachsen wieder heraus (pro Objekt phasenversetzt). Kein Wechsel zwischen Abbildungen mehr.
- Gurken sind gerundete Körper, Zinnfolie besteht aus neun zerknitterten Knäueln.

## [0.3.0] – 2026-12-19
### Hinzugefügt
- Auswahl der Darstellung: Hildegard-Sterne, Gouda-Pyramide, Gurken, Zinnfolie oder Vril-Analysenator.
- Animation der Abbildungen: **2D** (Drehung in der Ebene, Wandern, Pulsieren) und **3D** (Eulerwinkel Gier/Nick/Roll um den eigenen Schwerpunkt, Perspektive, Beleuchtung).
- **Morphen** zwischen allen Abbildungen, Tempo-Regler, Pause, Winkelanzeige (ADR 0006).
### Geändert
- Abbildungen sind jetzt Dreiecksmeshes statt fester Canvas-Zeichnungen; der Umschalter Abbildung/Analysenator ist in die Auswahl aufgegangen.

## [0.2.1] – 2026-12-19
### Geändert
- Hauptbereich zeigt entweder die **Abbildung** (Standard) oder den **Vril-Analysenator**, umschaltbar per Segment-Schalter. Das ViewModel hält dafür `BoardView`.

## [0.2.0] – 2026-12-19
### Geändert
- Hildegard-Brett zeigt nur noch graue Tetraedersterne (ein großer, vier kleine) auf hellem Grund, ohne Rahmen und Glas. Weitere Motive für Gouda, Gurke, Zinnfolie.
- Die bisherige Schichtansicht samt Anzeigen heißt jetzt **Vril-Analysenator** (ADR 0005).

## [0.2.0] – 2026-12-19
### Geändert
- Hildegard-Brett zeigt nur noch graue Tetraedersterne (ein großer, vier kleine) auf hellem Grund, ohne Rahmen und Glas. Weitere Motive für Gouda, Gurke, Zinnfolie.
- Die bisherige Schichtansicht samt Anzeigen heißt jetzt **Vril-Analysenator** (ADR 0005).

## [0.1.1] – 2026-12-19
### Behoben
- „Stream has already been listened to“ beim Start (graues Bild in Release): `selected$`, `telemetry$` und `history$` im ViewModel sind jetzt dauerhaft heiße Streams (`publishValue` + `connect` in `init()`). `shareValue` (refCount) abonnierte die Single-Subscription-Quellen erneut, sobald die ListView Widgets entsorgte.
### Hinzugefügt
- Widget-Test der `HomePage` (Rendern, Design-Wechsel) und Regressionstest für Mehrfach-Listener.
- Installation über `forge` (Staging der `.app` in `avi_app/dist/macos`).

## [0.1.0] – 2026-12-19
### Hinzugefügt
- Projektgerüst: `backend/avi_core` (Rust, Clean Architecture), `avi_app` (Flutter + flutter_rust_bridge).
- Vier Bauweisen: Hildegard'scher Orgon-Akkumulator, Gouda-Pyramiden-Resonator, Tesla-Gurken-Spule, Quanten-Zinnfolienhut-Matrix.
- Pseudo-Physik mit Mondphase, Intention, Skeptiker und WLAN-Smog; Urteilstexte inkl. „Placebo-Kollaps“.
- Flutter-UI: Bauweisen-Auswahl, Brett-Visualisierung mit Aura, Anzeigen, Verlaufsgraph, Regler (rxdart).
- Dokumentation: Rules, Architecture, ADR 0001–0004, Memory, Changelog.
- Tests: 10 Rust-Unit-Tests, 3 ViewModel-Tests.
