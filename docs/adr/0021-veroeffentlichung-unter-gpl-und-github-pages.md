# 0021 – Veröffentlichung unter GPL, PWA auf GitHub Pages

Datum: 2026-12-22 · Status: angenommen (ergänzt 0019)

## Kontext
Das Repo wird öffentlich und die PWA für alle angeboten. Qt für WebAssembly gibt es ohne kommerzielle Lizenz nur unter GPL-3.0.

## Entscheidung
- Das ganze Projekt steht unter GPL-3.0-or-later. Fremdkomponenten stehen in `THIRD-PARTY-NOTICES.md`; die Lizenztexte liegen jeder Auslieferung bei.
- GitHub Actions baut die PWA aus `main` und veröffentlicht sie auf GitHub Pages.
- `main` nimmt Änderungen per Pull Request mit bestandenen Prüfungen an (`.github/rulesets/main.json`).
- Private Notizen liegen außerhalb, im Arbeitsordner, der dieses Repo enthält.

## Folgen
- Wer die App weitergibt, muss den Quellcode unter derselben Lizenz anbieten.
- Neue Rust-Abhängigkeiten erfordern eine neu erzeugte `THIRD-PARTY-LICENSES.md`.
