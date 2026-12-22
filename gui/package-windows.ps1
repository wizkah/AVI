# Baut AVI, testet und legt die startfähige App in dist\ ab (Windows).
# Aufruf in einer x64-Developer-PowerShell: .\gui\package-windows.ps1 -Qt C:\Qt\6.8.3\msvc2022_64
param([Parameter(Mandatory)][string]$Qt)

$gui = $PSScriptRoot
$build = Join-Path $gui 'build'
$dist = Join-Path $gui 'dist'
$env:PATH = "$Qt\bin;$env:PATH"

function Invoke-Step([scriptblock]$Step) {
    & $Step
    if ($LASTEXITCODE -ne 0) { throw "Fehlgeschlagen: $Step" }
}

Invoke-Step { cmake -S $gui -B $build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_TRY_COMPILE_CONFIGURATION=Release "-DCMAKE_PREFIX_PATH=$Qt" }
Invoke-Step { cmake --build $build }
$env:QT_QPA_FONTDIR = "$env:WINDIR\Fonts"
Invoke-Step { ctest --test-dir $build --output-on-failure }

if (Test-Path $dist) { Remove-Item -Recurse -Force $dist }
Invoke-Step { cmake --install $build --component qml-module --prefix $dist }
Copy-Item (Join-Path $build 'Acroamatic Vril Impostator.exe') $dist
foreach ($file in 'LICENSE', 'THIRD-PARTY-NOTICES.md', 'THIRD-PARTY-LICENSES.md') { Copy-Item (Join-Path $gui "..\$file") $dist }

# Die Web-App für den eingebauten Server; vorher mit package-web.ps1 bauen.
$web = Join-Path $gui 'dist-web'
if (Test-Path (Join-Path $web 'avi.wasm')) { Copy-Item -Recurse $web (Join-Path $dist 'web') }
else { Write-Warning 'gui\dist-web fehlt: der Menüpunkt "Server" kann so nichts ausliefern.' }
Invoke-Step { windeployqt --release --no-translations --qmldir (Join-Path $gui 'qml') --qmlimport (Join-Path $dist 'qml') (Join-Path $dist 'Acroamatic Vril Impostator.exe') }
