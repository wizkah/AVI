# 0003 – Web-Ziel zurückgestellt

Status: ersetzt durch [0013](0013-qt-quick-mit-krelantis-ui.md) (2026-12-20)

**Kontext.** Browser als mögliches späteres Ziel. FRB-Web (WASM) erfordert Nightly-Rust und Cross-Origin-Isolation.

**Entscheidung.** Entwicklung zunächst für macOS, dann Android. Architektur hält Web offen (kein Threading im Kern, `avi_core` ohne OS-Abhängigkeiten). Alternativ später: `avi_core` direkt zu WASM und Dart-Gateway-Austausch.

**Konsequenzen.** Gateway-Port erlaubt späteren Austausch ohne Änderungen in Domain/Presentation.
