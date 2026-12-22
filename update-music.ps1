# Writes all song and cover paths into the FILES array in index.html.
# Folder layout: Artist/Album/songs (MusicBrainz Picard style)
# Usage: .\update-music.ps1   (keep this next to index.html)
$ErrorActionPreference = 'Stop'

$htmlPath = Join-Path $PSScriptRoot 'index.html'
$html = [IO.File]::ReadAllText($htmlPath)
$startMarker = '/* MUSIC:START */'
$start = $html.IndexOf($startMarker)
$end = $html.IndexOf('/* MUSIC:END */')

if ($start -lt 0 -or $end -lt $start) {
    Write-Error 'index.html has no MUSIC markers.'
}

$audioTypes = '.mp3', '.m4a', '.flac', '.ogg', '.opus', '.wav', '.aac'
$imageTypes = '.jpg', '.jpeg', '.png', '.webp', '.gif'
$hasFfmpeg = [bool](Get-Command ffmpeg -ErrorAction SilentlyContinue)

$paths = @()
$artists = Get-ChildItem -LiteralPath $PSScriptRoot -Directory | Where-Object Name -NotLike '.*'

foreach ($artist in $artists) {
    $albums = Get-ChildItem -LiteralPath $artist.FullName -Directory | Where-Object Name -NotLike '.*'

    foreach ($album in $albums) {
        $files = @(Get-ChildItem -LiteralPath $album.FullName -File | Where-Object Name -NotLike '.*')

        # If an album has no image file, copy the art embedded in a song to cover.jpg.
        # Needs ffmpeg; without it this step is skipped.
        $images = @($files | Where-Object { $imageTypes -contains $_.Extension })

        if ($hasFfmpeg -and $images.Count -eq 0) {
            $cover = Join-Path $album.FullName 'cover.jpg'

            foreach ($song in $files | Where-Object { $audioTypes -contains $_.Extension }) {
                ffmpeg -nostdin -v quiet -n -i $song.FullName -map 0:v:0 -frames:v 1 -c:v copy -update 1 $cover
                if (Test-Path -LiteralPath $cover) {
                    $files += Get-Item -LiteralPath $cover
                    break
                }
            }
        }

        foreach ($file in $files) {
            if (($audioTypes + $imageTypes) -contains $file.Extension) {
                $paths += "$($artist.Name)/$($album.Name)/$($file.Name)"
            }
        }
    }
}

# Escape each path so it is safe inside a JavaScript string.
$lines = foreach ($path in $paths) {
    $safe = $path.Replace('\', '\\').Replace('"', '\"').Replace('<', '\u003c')
    "      `"$safe`","
}

# Replace everything between the two markers with the new list.
$list = (@('    const FILES = [') + @($lines) + @('    ];')) -join "`n"
$newHtml = $html.Substring(0, $start + $startMarker.Length) + "`n" + $list + "`n    " + $html.Substring($end)

[IO.File]::WriteAllText($htmlPath, $newHtml)
Write-Host "Wrote $($paths.Count) files to index.html"