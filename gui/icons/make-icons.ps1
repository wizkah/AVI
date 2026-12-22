# Erzeugt aus der Stern-Geometrie die Icons: app.ico (Windows), app.icns (macOS) und star.png (Splashscreen).
# Die Ergebnisse sind eingecheckt; neu erzeugen nur, wenn sich der Stern ändert.
Add-Type -AssemblyName System.Drawing

$light = '#DBDFE7'; $mid = '#B4BEC9'; $dark = '#8F9BA9'
# Je Zacke ab oben im Uhrzeigersinn: linke und rechte Hälfte.
$points = @(($dark, $light), ($mid, $dark), ($light, $mid), ($dark, $light), ($mid, $dark), ($light, $mid))

function Get-Color([string]$hex) { [Drawing.ColorTranslator]::FromHtml($hex) }

function Get-Corner([double]$degrees, [double]$radius) {
    $angle = $degrees * [Math]::PI / 180
    [Drawing.PointF]::new(256 + $radius * [Math]::Cos($angle), 256 + $radius * [Math]::Sin($angle))
}

function Add-Star($canvas) {
    $centre = [Drawing.PointF]::new(256, 256)
    for ($i = 0; $i -lt 6; $i++) {
        $tip = -90 + 60 * $i
        foreach ($half in 0, 1) {
            $inner = Get-Corner ($tip - 30 + 60 * $half) 130
            $brush = [Drawing.SolidBrush]::new((Get-Color $points[$i][$half]))
            $canvas.FillPolygon($brush, [Drawing.PointF[]]@($centre, (Get-Corner $tip 225), $inner))
            $brush.Dispose()
        }
    }
}

# Abgerundete Kachel mit etwas Rand, wie sie Docks und Taskleisten erwarten.
function Add-Tile($canvas) {
    $shape = [Drawing.Drawing2D.GraphicsPath]::new()
    $left = 32; $size = 448; $round = 200
    $far = $left + $size - $round
    $shape.AddArc($left, $left, $round, $round, 180, 90)
    $shape.AddArc($far, $left, $round, $round, 270, 90)
    $shape.AddArc($far, $far, $round, $round, 0, 90)
    $shape.AddArc($left, $far, $round, $round, 90, 90)
    $shape.CloseFigure()
    $brush = [Drawing.SolidBrush]::new((Get-Color '#0D0817'))
    $canvas.FillPath($brush, $shape)
    $brush.Dispose(); $shape.Dispose()
}

function New-Png([int]$pixels, [bool]$tile) {
    $bitmap = [Drawing.Bitmap]::new($pixels, $pixels)
    $canvas = [Drawing.Graphics]::FromImage($bitmap)
    $canvas.SmoothingMode = 'AntiAlias'
    $canvas.PixelOffsetMode = 'HighQuality'
    $canvas.ScaleTransform($pixels / 512, $pixels / 512)
    if ($tile) {
        Add-Tile $canvas
        # Der Stern rückt auf der Kachel etwas ein.
        $canvas.TranslateTransform(256, 256); $canvas.ScaleTransform(0.78, 0.78); $canvas.TranslateTransform(-256, -256)
    }
    Add-Star $canvas
    $stream = [IO.MemoryStream]::new()
    $bitmap.Save($stream, [Drawing.Imaging.ImageFormat]::Png)
    $canvas.Dispose(); $bitmap.Dispose()
    , $stream.ToArray()
}

function Get-BigEndian([int]$value) {
    $bytes = [BitConverter]::GetBytes($value); [Array]::Reverse($bytes); , $bytes
}

function Save-Ico([string]$path) {
    $sizes = 16, 24, 32, 48, 64, 128, 256
    $images = @($sizes | ForEach-Object { , (New-Png $_ $true) })
    $out = [IO.MemoryStream]::new()
    $writer = [IO.BinaryWriter]::new($out)
    $writer.Write([uint16]0); $writer.Write([uint16]1); $writer.Write([uint16]$sizes.Count)
    $offset = 6 + 16 * $sizes.Count
    for ($i = 0; $i -lt $sizes.Count; $i++) {
        $edge = [byte]($sizes[$i] % 256)
        $writer.Write($edge); $writer.Write($edge); $writer.Write([byte]0); $writer.Write([byte]0)
        $writer.Write([uint16]1); $writer.Write([uint16]32)
        $writer.Write([uint32]$images[$i].Length); $writer.Write([uint32]$offset)
        $offset += $images[$i].Length
    }
    foreach ($image in $images) { $writer.Write([byte[]]$image) }
    [IO.File]::WriteAllBytes($path, $out.ToArray())
}

function Save-Icns([string]$path) {
    $types = [ordered]@{ icp4 = 16; icp5 = 32; ic11 = 32; ic12 = 64; ic07 = 128; ic13 = 256; ic08 = 256; ic14 = 512; ic09 = 512; ic10 = 1024 }
    $body = [IO.MemoryStream]::new()
    foreach ($type in $types.Keys) {
        $png = New-Png $types[$type] $true
        foreach ($part in [Text.Encoding]::ASCII.GetBytes($type), (Get-BigEndian ($png.Length + 8)), $png) {
            $body.Write([byte[]]$part, 0, $part.Length)
        }
    }
    $head = [Text.Encoding]::ASCII.GetBytes('icns') + (Get-BigEndian ([int]$body.Length + 8))
    [IO.File]::WriteAllBytes($path, [byte[]]($head + $body.ToArray()))
}

Save-Ico (Join-Path $PSScriptRoot 'app.ico')
Save-Icns (Join-Path $PSScriptRoot 'app.icns')
[IO.File]::WriteAllBytes((Join-Path $PSScriptRoot 'star.png'), (New-Png 512 $false))
