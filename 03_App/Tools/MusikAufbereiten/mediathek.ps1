# Baut aus einer Kopie der App-Dokumente (z. B. aus einem iPhone-Backup) eine sauber getaggte
# Mediathek im iTunes-Schema Interpret/Album/NN Titel.mp3 plus .m3u8-Wiedergabelisten.
# Probelauf ohne -Apply; die Zuordnungen stehen in mediathek_alben.ps1. Siehe T04 musik_aufbereitung.md.
param([string]$In = "C:\Claude_IPod_Classic\00_Eingang\_Aus_Backup", [string]$Out = "C:\Claude_IPod_Classic\00_Eingang\Mediathek", [switch]$Apply)
$tool = $PSScriptRoot
Add-Type -Path "$tool\Id3.cs"
. "$PSScriptRoot\mediathek_alben.ps1"
. "$tool\cover.ps1"

function Clean-Title([string]$t) {
  $t = $t -replace '[\u2019\u2018]', "'"
  for ($i = 0; $i -lt 3; $i++) {
    $t = $t -replace '\s*\[(HD|Audio HQ|\d{4} Remaster(ed)?)\]', ''
    $t = $t -replace '\s*\((Remastered( \d{4})?|\d{4} Remaster(ed)?|Remaster|HQ|HD|Audio|Official( Music)? (Video|Audio)|Lyrics|Original Mix)\)', ''
    $t = $t -replace '\s+(Lyrics|HD)$', ''
  }
  $t = $t -replace '\(mit ', '(feat. '
  return (($t -replace '\s{2,}', ' ').Trim())
}
function Norm([string]$s) { (($s.ToLower() -replace '[\u2019]', "'" -replace '\([^)]*\)|\[[^\]]*\]', '' -replace 'feat\..*$', '') -replace '[^a-z0-9äöüßñ]', '') }
function Clean-File([string]$s) { (($s -replace '[:]', ' -' -replace '[\\/]', '-' -replace '[\?\*"<>|]', '') -replace '\s+', ' ').Trim().TrimEnd('.', ' ') }
function Split-Feat([string]$artist, [string]$title) {
  if ($artist -match '^(.*?)\s+(feat\.|ft\.|featuring)\s+(.+)$' -and $title -notmatch 'feat\.') { return @($Matches[1], "$title (feat. $($Matches[3]))") }
  return @($artist, $title)
}
function Audio-Hash([string]$path, $tag) {
  $fs = [IO.File]::OpenRead($path); $fs.Position = $tag.AudioStart
  $len = [Math]::Min($fs.Length - $tag.AudioStart, 2MB); $buf = New-Object byte[] $len; [void]$fs.Read($buf, 0, $len)
  $total = $fs.Length - $tag.AudioStart; $fs.Close()
  return "$total-" + [BitConverter]::ToString([Security.Cryptography.SHA1]::Create().ComputeHash($buf))
}

$items = New-Object System.Collections.Generic.List[object]
$warn = New-Object System.Collections.Generic.List[string]
foreach ($f in Get-ChildItem -LiteralPath $In -Recurse -Filter *.mp3) {
  $rel = $f.FullName.Substring($In.Length + 1); $parts = $rel.Split('\'); $top = if ($parts.Count -gt 1) { $parts[0] } else { '' }
  $t = [Id3Tag]::Read($f.FullName)
  $title = Clean-Title $t.Text('TIT2'); $artist = $t.Text('TPE1').Trim()
  $o = [ordered]@{ Src = $f.FullName; Rel = $rel; Artist = $artist; Title = $title; Album = ''; AA = ''; Year = ''; Track = ''; Total = ''; Genre = $t.Text('TCON'); Comp = $false; Playlist = ''; Order = 0; Keep = $false; Prio = 3; Hash = (Audio-Hash $f.FullName $t) }
  if ($top -eq 'Paul Kalkbrenner') {
    $o.Keep = $true; $o.Prio = 0; $o.Album = $t.Text('TALB'); $o.AA = 'Paul Kalkbrenner'
  } elseif ($top -eq 'Bassstelze WarmUP') {
    $n = [int](($t.Text('TRCK') -split '/')[0]); $o.Album = 'Bassstelze WarmUP'; $o.AA = 'Bassstelze'; $o.Track = $n; $o.Total = 51; $o.Playlist = 'Bassstelze WarmUP'; $o.Order = $n; $o.Prio = 1
  } elseif ($GenreFolders -contains $top) {
    $o.Genre = $top; $o.Playlist = $top; $o.Order = 0; $o.Prio = 2
    $alb = $t.Text('TALB'); $aa = $t.Text('TPE2')
    if ($alb -and $alb -notmatch 'Sammlung$') { $o.Album = $alb; $o.AA = if ($aa -and $aa -ne 'Verschiedene Interpreten') { $aa } else { $artist }; $o.Year = $t.Text('TYER') + $t.Text('TDRC') }
    else { $o.Album = "$title - Single"; $o.AA = $artist; $o.Track = 1; $o.Total = 1; $o.Year = $t.Text('TYER') + $t.Text('TDRC') }
  } elseif ($top -eq 'Abba  Gold (Greatest Hits)') {
    $n = [int]($f.BaseName -split ' - ')[0]; $o.Artist = 'ABBA'; $o.AA = 'ABBA'; $o.Genre = 'Pop'
    $title = Clean-Title (($t.Text('TIT2') -replace ' - ABBA$', '') -replace '^Voulez Vous$', 'Voulez-Vous' -replace '^S\.O\.S\.$', 'SOS' -replace 'Crackin Up', "Crackin' Up" -replace '^On & On & On$', 'On and On and On')
    $o.Title = $title
    if ($n -le 19) { $o.Album = 'ABBA Gold - Greatest Hits'; $o.Year = 1992; $o.Track = $n; $o.Total = 19 }
    elseif ($n -le 39) { $o.Album = 'More ABBA Gold - More ABBA Hits'; $o.Year = 1993; $o.Track = $n - 19; $o.Total = 20 }
    else { $key = $title.ToLower(); if ($key -like 'medley*') { $key = 'medley' }; $r = $AbbaRest[$key]; if (-not $r) { $warn.Add("ABBA ohne Zuordnung: $title"); $r = @('ABBA',0) }; $o.Album = $r[0]; $o.Year = $r[1]; if ($r[0] -like '* - Single') { $o.Track = 1; $o.Total = 1 } }
  } elseif ($top -eq 'Italo Disco History') {
    $o.Album = 'Italo Disco History 1983'; $o.AA = 'Verschiedene Interpreten'; $o.Comp = $true; $o.Genre = 'Italo Disco'; $o.Year = 1983
    if (-not $artist) { $o.Artist = 'Flemming Dalum'; $o.Title = 'Italo Disco History 1983 (Megamix)' }
  } elseif ($top -eq 'Sets') {
    $o.Album = "$title - Single"; $o.AA = $artist; $o.Genre = 'DJ Set'; $o.Track = 1; $o.Total = 1; $o.Playlist = 'DJ-Sets'
  } elseif ($top -eq '') {
    $o.Artist = 'Verschiedene Interpreten'; $o.Album = 'The Best of Italo Disco Vol. 1'; $o.AA = 'Verschiedene Interpreten'; $o.Comp = $true; $o.Genre = 'Italo Disco'
  } elseif ($Albums.ContainsKey($top)) {
    $d = $Albums[$top]
    if ($top -eq 'Face Value') { $o.Title = Clean-Title (($f.BaseName -replace ' - Phil Collins$', '') -replace '^Phil Collins - ', '' -replace '\s*\[Audio HQ\] HD$', '') }
    if ($top -eq 'Ready to Die') { $o.Title = ($o.Title -replace '^The What$', 'The What (feat. Method Man)') }
    if ($top -eq 'Planet Pit') { $o.Title = $o.Title -replace 'Shake Senora', 'Shake Señora' }
    if ($top -eq 'Waveform Transmission Vol. 1') { $o.Title = $o.Title -replace ' - 2012 Remastered Version$', '' }
    if ($top -eq 'Calliforniacation' -and (Norm $o.Title) -eq 'apacherosepeacock') { $d = $Albums['Blood Sugar Sex Magik'] }
    $o.Artist = $d.Artist; $o.AA = $d.Artist; $o.Album = $d.Album; $o.Year = $d.Year; $o.Genre = $d.Genre; $o.Prio = 1
    $forceSingle = ($top -eq 'X' -and -not $t.Text('TALB'))
    if ($forceSingle -and $f.BaseName -match '-1$') { $o.Title = "$($o.Title) (Version 2)" }
    $nt = Norm $o.Title
    $idx = -1; for ($i = 0; $i -lt $d.Tracks.Count; $i++) { if ((Norm $d.Tracks[$i]) -eq $nt) { $idx = $i; break } }
    if ($idx -lt 0 -and $nt) { for ($i = 0; $i -lt $d.Tracks.Count; $i++) { $c = Norm $d.Tracks[$i]; if ($c -and ($nt.StartsWith($c) -or $c.StartsWith($nt))) { $idx = $i; break } } }
    # Exact version match for "Late Night (Mills Remix)"
    if ($top -eq 'Waveform Transmission Vol. 1' -and $o.Title -like '*Mills Remix*') { $idx = 8 }
    if ($forceSingle) { $idx = -1 }
    if ($idx -ge 0) { $o.Track = $idx + 1; $o.Total = $d.Tracks.Count }
    elseif ($d.Tracks.Count -gt 0) {
      # Not on the album: own single (X extras, live versions, remixes)
      $o.Album = "$($o.Title) - Single"; $o.Track = 1; $o.Total = 1; $o.Year = $(if ($top -eq 'X') { 2014 } else { $d.Year })
      if ($top -eq 'X') { $o.Title = ($o.Title -replace "^Don't \(remix\) \(feat\. Rick Ross\)$", "Don't (Remix) (feat. Rick Ross)" -replace '^Sing Live @ 1LIVE Radiokonzert$', 'Sing (Live @ 1LIVE Radiokonzert)'); $o.Album = "$($o.Title) - Single" }
      $warn.Add("Als Single (nicht auf $($d.Album)): $($o.Title)")
    }
  } else { $warn.Add("Unbekannter Ordner: $rel"); continue }
  $sp = Split-Feat $o.Artist $o.Title; $o.Artist = $sp[0]; $o.Title = $sp[1]
  if ($o.Album -like '* - Single' -and -not ($top -eq 'Abba  Gold (Greatest Hits)')) { $o.Album = (($o.Title -replace '\s*\(feat\.[^)]*\)', '') + ' - Single') }
  if ($o.AA -match ' feat\. ') { $o.AA = $o.Artist }
  if (-not $o.AA) { $o.AA = $o.Artist }
  $items.Add([pscustomobject]$o)
}

# Duplicates: same audio -> keep the best placed one, take over playlist membership.
$drop = New-Object System.Collections.Generic.List[object]
foreach ($g in ($items | Group-Object Hash | Where-Object Count -gt 1)) {
  $sorted = $g.Group | Sort-Object Prio, { $_.Rel -match '-1\.mp3$' }, Rel
  $keepIt = $sorted[0]
  foreach ($x in ($sorted | Select-Object -Skip 1)) { if ($x.Playlist -and -not $keepIt.Playlist) { $keepIt.Playlist = $x.Playlist }; if ($x.Playlist -and $keepIt.Playlist -ne $x.Playlist) { $keepIt | Add-Member -Force -NotePropertyName Playlist2 -NotePropertyValue $x.Playlist }; $drop.Add($x) }
}
$final = $items | Where-Object { $drop -notcontains $_ }

# Target paths
foreach ($x in $final) {
  $dir = if ($x.Comp) { Join-Path $Out (Join-Path 'Compilations' (Clean-File $x.Album)) } else { Join-Path $Out (Join-Path (Clean-File $x.AA) (Clean-File $x.Album)) }
  $name = if ($x.Keep) { Split-Path $x.Src -Leaf } elseif ($x.Comp) { '{0} - {1}.mp3' -f (Clean-File $x.Artist), (Clean-File $x.Title) } elseif ($x.Track) { '{0:D2} {1}.mp3' -f [int]$x.Track, (Clean-File $x.Title) } else { (Clean-File $x.Title) + '.mp3' }
  $x | Add-Member -Force -NotePropertyName Dst -NotePropertyValue (Join-Path $dir $name)
}
$dupDst = $final | Group-Object Dst | Where-Object Count -gt 1
foreach ($g in $dupDst) { $i = 2; foreach ($x in ($g.Group | Select-Object -Skip 1)) { $x.Dst = $x.Dst -replace '\.mp3$', " ($i).mp3"; $i++ }; $warn.Add("Gleicher Zielname: $($g.Name)") }

"Dateien: {0}, Dubletten entfernt: {1}, Ziel: {2}" -f $items.Count, $drop.Count, $final.Count
"--- Dubletten:"; $drop | ForEach-Object { "  " + $_.Rel }
"--- Hinweise:"; $warn | ForEach-Object { "  " + $_ }
$final | Select-Object @{n='Neu';e={$_.Dst.Substring($Out.Length + 1)}}, Artist, Title, Album, AA, Year, Track, Total, Genre, Comp, Playlist, Rel | Export-Csv (Join-Path (Split-Path $In) "_Mediathek_Plan.csv") -Delimiter ';' -Encoding utf8

if ($Apply) {
  $script:covers = 0
  if (Test-Path -LiteralPath $Out) { throw "Ziel existiert schon: $Out" }
  foreach ($x in $final) {
    New-Item -ItemType Directory -Force -Path (Split-Path $x.Dst) | Out-Null
    $t = [Id3Tag]::Read($x.Src)
    if (-not $x.Keep) {
      $t.SetText('TIT2', $x.Title); $t.SetText('TPE1', $x.Artist); $t.SetText('TPE2', $x.AA); $t.SetText('TALB', $x.Album)
      $t.SetText('TCON', $x.Genre); $t.SetText('TCMP', $(if ($x.Comp) { '1' } else { '' }))
      $t.SetText('TRCK', $(if ($x.Track) { if ($x.Total) { "$($x.Track)/$($x.Total)" } else { "$($x.Track)" } } else { '' }))
      $t.SetText('TPOS', '')
      if ($x.Year) { $t.SetText('TYER', ''); $t.SetText('TDRC', ''); if ($t.Version -eq 4) { $t.SetText('TDRC', "$($x.Year)") } else { $t.SetText('TYER', "$($x.Year)") } }
    }
    $t.Frames.RemoveAll({ param($fr) $fr.Id -eq 'COMM' -and ([Text.Encoding]::Latin1.GetString($fr.Data)) -match 'http|www\.|download|youtube|\.com' }) | Out-Null
    if (-not $t.HasPicture) {
      $img = Get-Cover $x.Album
      $hdr = [byte[]](@(0) + [Text.Encoding]::ASCII.GetBytes('image/jpeg') + @(0, 3, 0))
      $fr = New-Object Id3Frame; $fr.Id = 'APIC'; $fr.Data = [byte[]]($hdr + $img); $t.Frames.Add($fr)
      $script:covers++
    }
    $t.Write($x.Src, $x.Dst)
  }
  # Playlists (.m3u, paths relative to the Mediathek folder)
  $lists = @{}
  foreach ($x in $final) { foreach ($p in @($x.Playlist, $x.Playlist2)) { if ($p) { if (-not $lists[$p]) { $lists[$p] = New-Object System.Collections.Generic.List[object] }; $lists[$p].Add($x) } } }
  foreach ($k in $lists.Keys) {
    $entries = $lists[$k] | Sort-Object Order, Artist, Title
    $lines = @('#EXTM3U') + ($entries | ForEach-Object { "#EXTINF:-1,$($_.Artist) - $($_.Title)"; $_.Dst.Substring($Out.Length + 1).Replace('\', '/') })
    [IO.File]::WriteAllLines((Join-Path $Out "$k.m3u8"), $lines, (New-Object Text.UTF8Encoding $false))
  }
  "Geschrieben: $($final.Count) Dateien, $($lists.Count) Wiedergabelisten, $($script:covers) Cover erzeugt"
}
