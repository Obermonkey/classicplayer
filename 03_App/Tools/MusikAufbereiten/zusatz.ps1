# Ordnet einen Nachschub ganzer Alben (ein Ordner je Album) nach ADR-0007: Interpret/Album/NN Titel.mp3.
# Zuordnung und Titellisten stehen in zusatz_alben.ps1. Ohne -Apply nur Probelauf; die Quelle bleibt unverändert.
param([string]$In = "C:\Claude_IPod_Classic\00_Eingang\Musik2.0", [string]$Out = "C:\Claude_IPod_Classic\00_Eingang\Mediathek 2.0",
      [string]$Covers, [switch]$Apply)
Add-Type -Path "$PSScriptRoot\Id3.cs"
. "$PSScriptRoot\zusatz_alben.ps1"

# Comparison key: ignores case, punctuation, guests and edition notes, but keeps "(Reprise)", "(Rap)" etc.
function Key([string]$s) {
  $s = $s.ToLower() -replace '[\(\[](feat|ft|mit|prod|remastered|explicit)\b[^\)\]]*[\)\]]', '' -replace '\s(feat|ft)\. .*$', ''
  return $s -replace '[^\p{L}\p{Nd}]', ''
}
function Clean-File([string]$s) { (($s -replace ':', ' -' -replace '[\\/]', '-' -replace '[\?\*"<>|]', '') -replace '\s+', ' ').Trim().TrimEnd('.', ' ') }

$plan = New-Object System.Collections.Generic.List[object]; $errors = @()
foreach ($a in $ZusatzAlben) {
  $dir = Join-Path $In $a.Dir
  $keys = @{}; for ($i = 0; $i -lt $a.Tracks.Count; $i++) { $keys[(Key $a.Tracks[$i])] = $i }
  $used = @{}
  foreach ($f in Get-ChildItem -LiteralPath $dir -Filter *.mp3) {
    $title = [Id3Tag]::Read($f.FullName).Text('TIT2') -replace "^$([regex]::Escape($a.Artist))\s+[-\u2013]\s+", ''
    $k = Key $title; if ($ZusatzAlias[$k]) { $k = $ZusatzAlias[$k] }
    if (-not $keys.ContainsKey($k)) { $errors += "Nicht in der Titelliste: $($a.Album) / $title"; continue }
    if ($used[$k]) { $errors += "Doppelt: $($a.Album) / $title" }; $used[$k] = $true
    $n = $keys[$k] + 1; $new = $a.Tracks[$n - 1]
    $plan.Add([pscustomobject]@{ Src = $f.FullName; Alt = "$($a.Dir)\$($f.Name)"; Neu = "$(Clean-File $a.Artist)\$(Clean-File $a.Album)\$('{0:D2}' -f $n) $(Clean-File $new).mp3"
      Artist = $a.Artist; Title = $new; Album = $a.Album; Year = $a.Year; Genre = $a.Genre; Track = $n; Total = $a.Tracks.Count; Cover = $a.Cover; Lists = $a.Lists })
  }
  $missing = $a.Tracks | Where-Object { -not $used[(Key $_)] }
  "{0,-45} {1,2} von {2,2}{3}" -f "$($a.Artist) - $($a.Album)", $used.Count, $a.Tracks.Count, $(if ($missing) { "  fehlt: " + ($missing -join '; ') })
}
"Gesamt: $($plan.Count) von $((Get-ChildItem -LiteralPath $In -Recurse -Filter *.mp3).Count) Dateien"
$errors
if (($plan | Group-Object Neu | Where-Object Count -gt 1)) { throw 'Gleicher Zielname' }
$plan | Select-Object Alt, Neu, Artist, Title, Album, Year, Genre, Track, Total | Export-Csv "$In`_Plan.csv" -Delimiter ';' -Encoding utf8
if (-not $Apply) { return }
if ($errors) { throw 'Erst die Hinweise oben klären' }
if (Test-Path -LiteralPath $Out) { throw "Ziel existiert schon: $Out" }

foreach ($x in $plan) {
  $dst = Join-Path $Out $x.Neu; New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
  $t = [Id3Tag]::Read($x.Src)
  # Download leftovers and per-video thumbnails go; every track gets the album cover.
  [void]$t.Frames.RemoveAll({ param($fr) $fr.Id -in 'COMM', 'TXXX', 'WXXX', 'TSSE', 'TDRC', 'TYER', 'APIC' })
  $t.SetText('TIT2', $x.Title); $t.SetText('TPE1', $x.Artist); $t.SetText('TPE2', $x.Artist); $t.SetText('TALB', $x.Album)
  $t.SetText('TCON', $x.Genre); $t.SetText('TRCK', "$($x.Track)/$($x.Total)")
  $t.SetText($(if ($t.Version -eq 4) { 'TDRC' } else { 'TYER' }), "$($x.Year)")
  $fr = New-Object Id3Frame; $fr.Id = 'APIC'
  $fr.Data = [byte[]](@(0) + [Text.Encoding]::ASCII.GetBytes('image/jpeg') + @(0, 3, 0) + [IO.File]::ReadAllBytes((Join-Path $Covers "$($x.Cover).jpg")))
  $t.Frames.Add($fr); $t.Write($x.Src, $dst)
}
# Playlists: new tracks in album order, optionally after an existing list of the main library.
foreach ($name in $ZusatzListen.Keys) {
  $lines = @('#EXTM3U'); $base = $ZusatzListen[$name]
  if ($base) { $lines += Get-Content -LiteralPath (Join-Path (Split-Path $Out) "Mediathek\$base.m3u8") -Encoding utf8 | Select-Object -Skip 1 | ForEach-Object { if ($_ -like '#*') { $_ } else { "../Mediathek/$_" } } }
  $lines += $plan | Where-Object { $_.Lists -contains $name } | Sort-Object Artist, Year, Album, Track | ForEach-Object { "#EXTINF:-1,$($_.Artist) - $($_.Title)"; $_.Neu.Replace('\', '/') }
  [IO.File]::WriteAllLines((Join-Path $Out "$name.m3u8"), [string[]]$lines, (New-Object Text.UTF8Encoding $false))
}
"Geschrieben: $($plan.Count) Dateien, $($ZusatzListen.Count) Wiedergabelisten"
