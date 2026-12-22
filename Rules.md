# Rules

Feste Regeln für Architektur und Code. Sie gelten während der Implementierung unverändert.
Änderungen nur über einen neuen ADR in `docs/adr/`.

## Architektur
1. **Clean Architecture.** Abhängigkeiten zeigen ausschließlich nach innen: `infrastructure/data` → `application` → `domain`. Innere Schichten kennen äußere nicht.
2. **Domain ist framework-frei.** Rust: keine Crates außer `std`. C++: in `domain/` nur QtCore-Werttypen.
3. **Ports & Adapter.** Alles Äußere (Zufall, Katalog, Sensor, Backend-Zugriff) steht hinter einem Trait bzw. einer abstrakten Klasse in der Anwendungs-/Domain-Schicht.
4. **Backend/Frontend-Grenze.** Rust enthält die gesamte Fachlogik. Qt präsentiert nur. `backend/avi_ffi` (C-Schnittstelle) enthält ausschließlich Mapping, keine Fachlogik.
5. **Komposition an einer Stelle.** Konkrete Klassen werden nur im Composition Root (`gui/src/main.cpp`, FFI-Einstieg) verdrahtet. Kein globaler Zustand, keine Service-Locator.
6. **Zeit und Zufall sind injiziert.** Keine Systemuhr, kein globaler RNG in Domain/Application. Simulation erhält `dt_ms` und `NoiseSource`.

## Coding
1. **SOLID**, insbesondere SRP und DIP.
2. **IOSP.** Eine Funktion ist entweder *Operation* (rechnet, keine Aufrufe eigener Funktionen höherer Ebene) oder *Integration* (ruft nur auf, rechnet nicht).
3. **IODA.** Integration → Operation → Daten → Adapter: Fachlogik als reine Funktionen auf Daten; I/O nur in Adaptern.
4. **Single Level of Abstraction** pro Funktion. Funktionen sind kurz (Richtwert ≤ 20 Zeilen).
5. **Separation of Concerns.** Darstellung, Zustand, Fachlogik und Datenzugriff liegen in getrennten Dateien/Schichten.
6. **Reaktiver Zustand** über Qt-Properties und Signale. QML liest nur, es hält keinen Fachzustand.
7. **Fehler explizit.** Rust: `Result` statt Panic. Kein `unwrap()` außerhalb von Tests.
8. **Namen** sprechen Fachsprache (Orgon-Fluss, Vril-Resonanz); Kommentare erklären das *Warum*.
9. **Tests.** Jede Operation und jeder Use Case hat Unit-Tests. Presentation wird gegen ein Fake-Gateway getestet.
10. **Immutability** als Standard (`const`, unveränderliche Entitäten).

## Oberfläche
- Bedienelemente und Gestaltung kommen aus `krelantis::ui`; die Bibliothek wird nicht in AVI angepasst.

## Prozess
- Kleine, abgeschlossene Änderungen; jede Änderung landet im `Changelog.md`.
- Neue Designs: nur Daten im Katalog (`static_catalog.rs`), keine Änderungen an Logik (Open/Closed).
- Installation lokal gebauter Apps ausschließlich über `forge`.
