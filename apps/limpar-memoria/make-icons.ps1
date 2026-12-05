Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot "res\drawable-xhdpi"
New-Item -ItemType Directory -Force $out | Out-Null

function New-Art([int]$w, [int]$h, [string]$path, [bool]$withText) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear([System.Drawing.Color]::FromArgb(255, 18, 24, 38))

    $s = [Math]::Min($w, $h)
    $cx = if ($withText) { $h / 2 + 10 } else { $w / 2 }
    $cy = $h / 2
    $r = $s * 0.34

    $ring = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 64, 200, 140)), ($s * 0.07)
    $g.DrawArc($ring, [float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r), -60, 300)
    $tip = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 64, 200, 140))
    $ax = $cx + $r * [Math]::Cos(-60 * [Math]::PI / 180)
    $ay = $cy + $r * [Math]::Sin(-60 * [Math]::PI / 180)
    $a = $s * 0.11
    $pts = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF ([float]($ax - $a)), ([float]($ay - $a * 0.2))),
        (New-Object System.Drawing.PointF ([float]($ax + $a * 0.9)), ([float]($ay - $a * 0.6))),
        (New-Object System.Drawing.PointF ([float]($ax + $a * 0.2)), ([float]($ay + $a)))
    )
    $g.FillPolygon($tip, $pts)

    $font = New-Object System.Drawing.Font "Segoe UI", ([float]($s * 0.17)), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
    $white = [System.Drawing.Brushes]::White
    $fmt = New-Object System.Drawing.StringFormat
    $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
    $g.DrawString("RAM", $font, $white, [float]$cx, [float]$cy, $fmt)

    if ($withText) {
        $big = New-Object System.Drawing.Font "Segoe UI", ([float]($h * 0.15)), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
        $left = New-Object System.Drawing.StringFormat
        $left.LineAlignment = 'Center'
        $g.DrawString("Limpar`nMemória", $big, $white, [float]($h + 10), [float]$cy, $left)
    }

    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
}

New-Art 192 192 (Join-Path $out "icon.png") $false
New-Art 320 180 (Join-Path $out "banner.png") $true
Get-ChildItem $out | Select-Object Name, Length
