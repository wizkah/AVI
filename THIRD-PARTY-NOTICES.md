# Fremdkomponenten

Der Acroamatic Vril Impostator steht unter der GNU General Public License, Version 3 oder neuer ([LICENSE](LICENSE)).
Er baut auf folgenden Komponenten auf.

| Komponente | Lizenz | Verwendung |
|---|---|---|
| [Qt 6.8](https://www.qt.io/) ([Quellcode](https://download.qt.io/archive/qt/6.8/)) | LGPL-3.0 / GPL-3.0; Qt für WebAssembly nur GPL-3.0 | Oberfläche; im Web statisch gebunden |
| [krelantis::ui](https://github.com/wizkah/krelantis.ui) | MIT | Bedienelemente und Gestaltung |
| [Emscripten](https://emscripten.org/) | MIT / NCSA | Laufzeit der Web-App |
| [Rust-Standardbibliothek](https://www.rust-lang.org/) | MIT / Apache-2.0 | Kern |
| Rust-Crates | siehe [THIRD-PARTY-LICENSES.md](THIRD-PARTY-LICENSES.md) | Kern und Server |

## krelantis::ui

```text
MIT License

Copyright (c) 2026 Alexander Benedix

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
