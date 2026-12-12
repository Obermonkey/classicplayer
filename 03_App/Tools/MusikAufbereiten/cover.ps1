Add-Type -AssemblyName System.Drawing

$colors = @{
  'Techno' = @('#1f2a44','#0b0f1a'); 'Trance' = @('#3b2a6b','#120b26'); 'House' = @('#b0432b','#3d140c')
  'Deep House' = @('#1f5c5a','#082221'); 'Tech House' = @('#4a4f57','#15171a'); 'Italo Disco' = @('#c2307a','#3a0b24')
  'Nu Disco' = @('#d9822b','#4a2508'); 'Disco' = @('#c9a227','#3d3008'); 'Dub Techno' = @('#2d4a3a','#0c1711')
  'Dubstep' = @('#2b2b2b','#000000'); 'Bassstelze WarmUP' = @('#203a5c','#05101e')
}
$coverCache = @{}
function Get-Cover([string]$name) {
  if ($coverCache.ContainsKey($name)) { return $coverCache[$name] }
  $c = $colors[$name]; if (-not $c) { $c = @('#444444','#111111') }
  $bmp = New-Object System.Drawing.Bitmap 600, 600
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
  $rect = New-Object System.Drawing.Rectangle 0, 0, 600, 600
  $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, ([System.Drawing.ColorTranslator]::FromHtml($c[0])), ([System.Drawing.ColorTranslator]::FromHtml($c[1])), 60.0
  $g.FillRectangle($brush, $rect)
  # Concentric rings as a quiet record motif
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 255, 255, 255)), 2
  foreach ($r in 60, 120, 180, 240, 300, 360) { $g.DrawEllipse($pen, 420 - $r, 160 - $r, 2 * $r, 2 * $r) }
  $white = [System.Drawing.Brushes]::White
  $soft = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 255, 255, 255))
  $small = New-Object System.Drawing.Font 'Arial', 22, ([System.Drawing.FontStyle]::Bold)
  $area = New-Object System.Drawing.RectangleF 40, 380, 520, 190
  $size = 60
  do {
    $font = New-Object System.Drawing.Font 'Arial', $size, ([System.Drawing.FontStyle]::Bold)
    $m = $g.MeasureString($name, $font, [int]$area.Width)
    $size -= 2
  } while ($m.Height -gt $area.Height -and $size -gt 20)
  $g.DrawString('SAMMLUNG', $small, $soft, 42, 318)
  $g.FillRectangle($white, 46, 300, 80, 6)
  $g.DrawString($name, $font, $white, $area)
  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Jpeg)
  $g.Dispose(); $bmp.Dispose()
  $coverCache[$name] = $ms.ToArray()
  return $coverCache[$name]
}


