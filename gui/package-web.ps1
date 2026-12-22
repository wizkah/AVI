# Baut AVI für den Browser (WebAssembly) und legt die PWA in dist-web\ ab.
# .\gui\package-web.ps1 -Qt D:\tools\Qt\6.8.3 -Emsdk D:\tools\emsdk
# -Qt ist der Ordner mit wasm_singlethread und dem Host-Kit msvc2022_64; emsdk in der zu Qt passenden Version.
param(
    [Parameter(Mandatory)][string]$Qt,
    [Parameter(Mandatory)][string]$Emsdk
)

$gui = $PSScriptRoot
$build = Join-Path $gui 'build-web'
$dist = Join-Path $gui 'dist-web'

function Invoke-Step([scriptblock]$Step) {
    & $Step
    if ($LASTEXITCODE -ne 0) { throw "Fehlgeschlagen: $Step" }
}

. (Join-Path $Emsdk 'emsdk_env.ps1') | Out-Null

# CMake und Ninja notfalls aus den Visual Studio Build Tools.
if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) {
    $vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
    $tools = "$vs\Common7\IDE\CommonExtensions\Microsoft\CMake"
    $env:PATH = "$tools\CMake\bin;$tools\Ninja;$env:PATH"
}

Invoke-Step { & "$Qt\wasm_singlethread\bin\qt-cmake.bat" -S $gui -B $build -G Ninja -DCMAKE_BUILD_TYPE=Release "-DQT_HOST_PATH=$Qt\msvc2022_64" }
Invoke-Step { cmake --build $build --target avi }

# Den Ordner selbst behalten: ein laufender Testserver hält ihn offen.
New-Item -ItemType Directory -Force $dist | Out-Null
Get-ChildItem $dist | Remove-Item -Recurse -Force
Copy-Item (Join-Path $gui 'web\*') $dist
foreach ($file in 'LICENSE', 'THIRD-PARTY-NOTICES.md', 'THIRD-PARTY-LICENSES.md') { Copy-Item (Join-Path $gui "..\$file") $dist }
foreach ($file in 'avi.js', 'avi.wasm', 'qtloader.js') { Copy-Item (Join-Path $build $file) $dist }

# Neuer Inhalt, neuer Cache: die Version ist die Prüfsumme aller ausgelieferten Dateien.
$sums = (Get-ChildItem $dist -File | Sort-Object Name | Get-FileHash).Hash -join ''
$stream = [IO.MemoryStream]::new([Text.Encoding]::ASCII.GetBytes($sums))
$version = (Get-FileHash -InputStream $stream).Hash.Substring(0, 12)
$worker = Join-Path $dist 'sw.js'
$text = [IO.File]::ReadAllText($worker).Replace('__VERSION__', $version)
[IO.File]::WriteAllText($worker, $text)
