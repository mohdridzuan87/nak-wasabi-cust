# Draws the Nak Wasabi Cust icons (WhatsApp green, white chat bubble, green "W") into ..\icons
Add-Type -AssemblyName System.Drawing
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'icons'
New-Item -ItemType Directory -Force $out | Out-Null
$green = [System.Drawing.ColorTranslator]::FromHtml('#25D366')
$dark  = [System.Drawing.ColorTranslator]::FromHtml('#1FB855')

function New-Icon([int]$size, [string]$file, [string]$mode) {
  # mode: round = rounded square on transparent, full = full-bleed square, maskable = full-bleed with extra safe margin
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
  $g.Clear([System.Drawing.Color]::Transparent)
  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush ([System.Drawing.Point]::new(0,0)), ([System.Drawing.Point]::new($size,$size)), $green, $dark
  if ($mode -eq 'round') {
    $r = $size * 0.22; $d = $r * 2
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddArc(0, 0, $d, $d, 180, 90); $p.AddArc($size - $d, 0, $d, $d, 270, 90)
    $p.AddArc($size - $d, $size - $d, $d, $d, 0, 90); $p.AddArc(0, $size - $d, $d, $d, 90, 90); $p.CloseFigure()
    $g.FillPath($bg, $p)
  } else { $g.FillRectangle($bg, 0, 0, $size, $size) }
  $scale = if ($mode -eq 'maskable') { 0.56 } else { 0.66 }
  $bw = $size * $scale; $bh = $bw * 0.84
  $bx = ($size - $bw) / 2; $by = ($size - $bh) / 2 - $size * 0.03
  $white = [System.Drawing.Brushes]::White
  $g.FillEllipse($white, $bx, $by, $bw, $bh)
  $tail = [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new($bx + $bw * 0.18, $by + $bh * 0.78),
    [System.Drawing.PointF]::new($bx + $bw * 0.06, $by + $bh * 1.12),
    [System.Drawing.PointF]::new($bx + $bw * 0.42, $by + $bh * 0.94))
  $g.FillPolygon($white, $tail)
  $font = New-Object System.Drawing.Font 'Arial', ([single]($bh * 0.62)), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
  $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
  $rect = New-Object System.Drawing.RectangleF $bx, ($by + $bh * 0.04), $bw, $bh
  $g.DrawString('W', $font, (New-Object System.Drawing.SolidBrush $green), $rect, $sf)
  $g.Dispose()
  $bmp.Save((Join-Path $out $file), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}
New-Icon 192 'icon-192.png' 'round'
New-Icon 512 'icon-512.png' 'round'
New-Icon 512 'maskable-512.png' 'maskable'
New-Icon 180 'apple-touch-icon.png' 'full'
Get-ChildItem $out | Select-Object Name, Length
