# 0001 – Rust-Kern mit Flutter-Frontend über flutter_rust_bridge

Status: ersetzt durch [0013](0013-qt-quick-mit-krelantis-ui.md) (2026-12-20)

**Kontext.** Fachlogik in Rust, UI in Flutter, Ziele macOS → Android (→ Web). Alternativen: lokaler Server (HTTP/WebSocket), reines FFI von Hand.

**Entscheidung.** `flutter_rust_bridge` v2 mit cargokit. Der Fachkern `avi_core` ist ein eigenständiges Crate ohne FRB-Abhängigkeit; `avi_app/rust` ist ein dünner Adapter.

**Konsequenzen.** Kern testbar mit `cargo test`. Bindings werden generiert (`flutter_rust_bridge_codegen generate`). Android-Build benötigt NDK und Rust-Targets.
