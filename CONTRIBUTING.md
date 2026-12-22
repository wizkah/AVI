# Mitmachen

Schön, dass du mitmachst. Vorschläge für Blödsinn sind willkommen.

- Für Größeres bitte zuerst ein Issue anlegen.
- Es gelten [Rules.md](Rules.md) und [Architecture.md](Architecture.md); Abweichungen brauchen einen neuen ADR in [`docs/adr/`](docs/adr/).
- Sichtbare Änderungen kommen ins [Changelog.md](Changelog.md). Doku und Oberfläche sind deutsch, Code-Bezeichner englisch.
- Sicherheitslücken nicht als Issue melden, siehe [SECURITY.md](SECURITY.md).

## Prüfen

Das läuft auch in der CI:

```sh
cargo test --manifest-path backend/avi_core/Cargo.toml --locked
cargo test --manifest-path backend/avi_server/Cargo.toml --locked
cargo test --manifest-path backend/avi_ffi/Cargo.toml --locked
```

Oberfläche samt Qt-Tests: `gui/build.sh` oder `gui\package-windows.ps1`.

## Lizenz

Mit einem Beitrag stimmst du zu, dass er wie das Projekt unter GPL-3.0-or-later steht.
