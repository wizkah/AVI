# Acroamatic Vril Impostator

[![CI](https://github.com/wizkah/AVI/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/wizkah/AVI/actions/workflows/ci.yml)
[![PWA](https://github.com/wizkah/AVI/actions/workflows/pages.yml/badge.svg?branch=main)](https://github.com/wizkah/AVI/actions/workflows/pages.yml)

Ein Esoterik-Brett-Simulator, der sich nicht ernst nimmt. Das ist **Satire**: Orgon, Vril und alle Messwerte sind frei erfunden, nichts davon wirkt.

**Im Browser ausprobieren:** <https://wizkah.github.io/AVI/>

<p align="center"><img src="docs/qr-pwa.svg" alt="QR-Code zur Web-App: https://wizkah.github.io/AVI/" width="220"></p>

Die Web-App lässt sich installieren und startet dann auch ohne Netz. Kompass und Standort nutzt sie nur mit Freigabe; beide bleiben auf dem Gerät. Ausgeliefert wird die Seite von GitHub Pages, GitHub sieht dabei wie jeder Hoster die IP-Adresse.

## Bauen

| Ziel | Aufruf | Voraussetzungen |
|---|---|---|
| Desktop (macOS) | `gui/build.sh` | Qt ≥ 6.8 mit Shader Tools, CMake, Ninja, Rust |
| Desktop (Windows) | `gui\package-windows.ps1 -Qt <Kit>` in einer x64-Developer-PowerShell | wie oben, MSVC 2022 |
| Web-App | `gui\package-web.ps1 -Qt <Qt-Ordner> -Emsdk <emsdk>` | Kit `wasm_singlethread`, emsdk 3.1.56, Rust 1.86.0 mit `wasm32-unknown-emscripten` |

[krelantis::ui](https://github.com/wizkah/krelantis.ui) holt der Build selbst.

## Dokumentation

[Architektur](Architecture.md) · [Regeln](Rules.md) · [Entscheidungen](docs/adr/) · [Changelog](Changelog.md) · [Mitmachen](CONTRIBUTING.md) · [Sicherheit](SECURITY.md)

## Lizenz

[GNU General Public License v3.0 oder neuer](LICENSE), ohne jede Gewähr. Fremdkomponenten: [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
