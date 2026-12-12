# Skala ikon Codex (icons/source-codex.png) ke saiz PWA. Jalankan: powershell -File tools\make-icons-from-codex.ps1
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$src = [System.Drawing.Image]::FromFile((Join-Path $root 'icons\source-codex.png'))
function New-Icon([string]$name, [int]$size, [double]$scale, [bool]$fillBg, [bool]$round = $false) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
  if ($fillBg) {
    $br = New-Object System.Drawing.Drawing2D.LinearGradientBrush ([System.Drawing.Point]::new(0,0)), ([System.Drawing.Point]::new($size,$size)), ([System.Drawing.Color]::FromArgb(23,212,97)), ([System.Drawing.Color]::FromArgb(0,150,138))
    $g.FillRectangle($br, 0, 0, $size, $size)
  }
  $d = [int]($size * $scale); $o = [int](($size - $d) / 2)
  # sumber Codex ada sudut hitam bulat: potong ke dalam supaya petak penuh
  $crop = [int]($src.Width * 0.072)
  $srcRect = New-Object System.Drawing.Rectangle $crop, $crop, ($src.Width - 2*$crop), ($src.Height - 2*$crop)
  $dstRect = New-Object System.Drawing.Rectangle $o, $o, $d, $d
  if ($round) {
    $r = [single]($d * 0.225) * 2
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $gp.AddArc($o, $o, $r, $r, 180, 90); $gp.AddArc($o + $d - $r, $o, $r, $r, 270, 90)
    $gp.AddArc($o + $d - $r, $o + $d - $r, $r, $r, 0, 90); $gp.AddArc($o, $o + $d - $r, $r, $r, 90, 90); $gp.CloseFigure()
    $g.SetClip($gp)
  }
  $g.DrawImage($src, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose()
  $bmp.Save((Join-Path $root "icons\$name"), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
}
New-Icon 'icon-192.png' 192 1.0 $false $true
New-Icon 'icon-512.png' 512 1.0 $false $true
New-Icon 'maskable-512.png' 512 0.8 $true
New-Icon 'apple-touch-icon.png' 180 1.0 $true
$src.Dispose()
'icons ok'

