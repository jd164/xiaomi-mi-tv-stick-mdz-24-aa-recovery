# Builds icon.png and banner.png from the icon inside the NOS TV APK (extract the .apkm and point -NosIcon at its icon.png).
param(
    [Parameter(Mandatory = $true)]
    [string]$NosIcon
)

Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot "res\drawable-xhdpi"
New-Item -ItemType Directory -Force $out | Out-Null
$src = [System.Drawing.Image]::FromFile((Resolve-Path $NosIcon).Path)

$icon = New-Object System.Drawing.Bitmap 192, 192
$g = [System.Drawing.Graphics]::FromImage($icon)
$g.InterpolationMode = 'HighQualityBicubic'
$g.DrawImage($src, 0, 0, 192, 192)
$icon.Save((Join-Path $out "icon.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $icon.Dispose()

$banner = New-Object System.Drawing.Bitmap 320, 180
$g = [System.Drawing.Graphics]::FromImage($banner)
$g.SmoothingMode = 'AntiAlias'
$g.InterpolationMode = 'HighQualityBicubic'
$g.TextRenderingHint = 'AntiAliasGridFit'
$g.Clear([System.Drawing.Color]::FromArgb(255, 18, 18, 18))
$g.DrawImage($src, 20, 40, 100, 100)
$font = New-Object System.Drawing.Font "Segoe UI", 40, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
$fmt = New-Object System.Drawing.StringFormat
$fmt.LineAlignment = 'Center'
$g.DrawString("NOS TV", $font, [System.Drawing.Brushes]::White, [float]135, [float]90, $fmt)
$banner.Save((Join-Path $out "banner.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $banner.Dispose(); $src.Dispose()

Get-ChildItem $out | Select-Object Name, Length
