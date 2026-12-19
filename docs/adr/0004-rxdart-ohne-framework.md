# 0004 – rxdart ohne weiteres State-Management-Framework

Status: akzeptiert (2026-12-19)

**Kontext.** Gefordert: Reactive Extensions. Zusatzframeworks (Bloc, Riverpod) bringen mehr als nötig.

**Entscheidung.** ViewModel mit `BehaviorSubject` und rxdart-Operatoren (`switchMap`, `scan`, `shareValue`); Widgets nutzen `StreamBuilder`. Verdrahtung manuell im Composition Root.

**Konsequenzen.** Wenig Abhängigkeiten, Streams passen direkt zur Telemetrie. Bei wachsender UI ggf. neuer ADR.
