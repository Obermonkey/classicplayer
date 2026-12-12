param([Parameter(Mandatory)][string]$Root, [Parameter(Mandatory)][string]$Mapping, [switch]$DryRun)
# Applies mapping.txt: writes tags, adds a genre cover where none exists, renames and sorts into Musik/<Genre>/.
Add-Type -Path "$PSScriptRoot\Id3.cs"
. "$PSScriptRoot\cover.ps1"

function Clean-FileName([string]$s) {
  $s = $s -replace '[:]', ' -' -replace '[\\/]', '-' -replace '[\?\*"<>|]', ''
  $s = ($s -replace '\s+', ' ').Trim().TrimEnd('.', ' ')
  return $s
}

$junk = 'http|www\.|download|free dl|mediahuman|youtube|soundcloud|\.com'
$log = New-Object System.Collections.Generic.List[object]
$lines = Get-Content -LiteralPath $Mapping -Encoding utf8 | Where-Object { $_ -and -not $_.StartsWith('#') }
foreach ($line in $lines) {
  $p = $line.Split('|')
  $rel, $artist, $title, $genre, $album, $track = $p[0], $p[1], $p[2], $p[3], $p[4], $p[5]
  $src = Join-Path $Root $rel
  if (-not (Test-Path -LiteralPath $src)) { Write-Warning "Fehlt: $rel"; continue }
  $isSet = [bool]$track
  if ($isSet) {
    $dir = Join-Path $Root "Musik\$album"
    $name = '{0:D2} - {1} - {2}.mp3' -f [int]$track, (Clean-FileName $artist), (Clean-FileName $title)
  } else {
    $dir = Join-Path $Root "Musik\$genre"
    $name = '{0} - {1}.mp3' -f (Clean-FileName $artist), (Clean-FileName $title)
  }
  $dst = Join-Path $dir $name
  $n = 2
  while ((Test-Path -LiteralPath $dst) -and ((Resolve-Path -LiteralPath $dst).Path -ne (Resolve-Path -LiteralPath $src).Path)) {
    $dst = Join-Path $dir ($name -replace '\.mp3$', " ($n).mp3"); $n++
  }
  $log.Add([pscustomobject]@{ Alt = $rel; Neu = $dst.Substring($Root.Length + 1); Interpret = $artist; Titel = $title; Genre = $genre })
  if ($DryRun) { continue }

  $t = [Id3Tag]::Read($src)
  $t.SetText('TIT2', $title)
  $t.SetText('TPE1', $artist)
  $t.SetText('TCON', $genre)
  if ($isSet) {
    $t.SetText('TALB', $album); $t.SetText('TPE2', 'Bassstelze'); $t.SetText('TRCK', "$track/51"); $t.SetText('TCMP', '')
  } elseif ($album) {
    $t.SetText('TALB', $album); $t.SetText('TPE2', $artist); $t.SetText('TCMP', ''); $t.SetText('TRCK', '')
  } else {
    $t.SetText('TALB', "$genre Sammlung"); $t.SetText('TPE2', 'Verschiedene Interpreten'); $t.SetText('TCMP', '1'); $t.SetText('TRCK', '')
  }
  # Download junk in comments
  $t.Frames.RemoveAll({ param($f) $f.Id -eq 'COMM' -and ([Id3Tag]::DecodeText($f.Data, 0, [ref]0) + [Text.Encoding]::Latin1.GetString($f.Data)) -match $junk }) | Out-Null
  if (-not $t.HasPicture) {
    $coverName = if ($isSet) { $album } else { $genre }
    $img = Get-Cover $coverName
    $hdr = [byte[]](@(0) + [Text.Encoding]::ASCII.GetBytes('image/jpeg') + @(0, 3, 0))
    $f = New-Object Id3Frame
    $f.Id = 'APIC'; $f.Data = [byte[]]($hdr + $img)
    $t.Frames.Add($f)
  }
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $t.Write($src, $src)
  if ($src -ne $dst) { Move-Item -LiteralPath $src -Destination $dst }
}
if ($DryRun) { $log | Format-Table Neu -AutoSize | Out-String -Width 300 }
elseif ($log.Count) { $log | Export-Csv -LiteralPath (Join-Path $Root ('Musik\_Umbenennung_' + (Get-Date -Format 'yyyyMMdd_HHmm') + '.csv')) -Encoding utf8 -Delimiter ';' }
"$($log.Count) Einträge" + $(if ($DryRun) { ' (Probelauf)' } else { '' })

