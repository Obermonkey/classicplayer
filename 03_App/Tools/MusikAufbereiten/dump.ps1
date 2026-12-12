param([string]$Root, [string]$Out)
Add-Type -Path "$PSScriptRoot\Id3.cs"
$rows = foreach ($f in Get-ChildItem -LiteralPath $Root -Recurse -Filter *.mp3) {
  $t = [Id3Tag]::Read($f.FullName)
  [pscustomobject]@{
    Folder = $f.Directory.Name; File = $f.Name; V = $t.Version
    Title = $t.Text('TIT2'); Artist = $t.Text('TPE1'); AlbumArtist = $t.Text('TPE2'); Album = $t.Text('TALB')
    Genre = $t.Text('TCON'); Track = $t.Text('TRCK'); Year = $t.Text('TYER') + $t.Text('TDRC'); Pic = $t.HasPicture
    Comment = $t.Comments(); Frames = (($t.Frames | ForEach-Object Id | Sort-Object -Unique) -join ',')
  }
}
$rows | Export-Csv -LiteralPath $Out -NoTypeInformation -Encoding utf8 -Delimiter "`t"
"$($rows.Count) Dateien"
