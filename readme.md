# HTMUSICL - HTML Music a not-served Navidrome alternative

<table> <tr> <td align="center" width="80%">
<img src="https://raw.githubusercontent.com/praxham/htmusicl/refs/heads/main/desktop-screenshot.png"/></td>
<td align="center" width="20%"> <img src="https://raw.githubusercontent.com/praxham/htmusicl/refs/heads/main/mobile-screenshot.png"/></tr> </table>

It is a Navidrome/Apple Music/Spotify or any music streaming platform for that matter alternative without any Docker container or any "server" for that matter. Place the index.html and update-music script file in your music folder (can be accessed on other devices also) and run the updater script (available for Linux, macOS and Windows), then open index.html in any modern browser. With the help of SMB or FTP you can access it on other devices on the same network too.

> [!WARNING]
> This is not "served" HTML, hence there's no encryption or security. If you plan to use it on a network, please use it on top of SMB or FTP or any other networking protocol with a robust password. The lack of encryption and security is a design decision. I didn't want to give people PTSD of Apple Music or Spotify or any other "cloud" for that matter, and wanted to keep the setup simple and "customizable". For me, the part of "signing in", even on a local network I know for sure is secure, is dumb. If you want security built into it, feel free to fork and add it yourself or ask an LLM to do it.

> [!IMPORTANT]
> Since it's not served, the website doesn't notice when the folder contents change. Run the updater script again after adding, renaming or deleting music. This is meant to be used where folder contents don't change that much, or where you can easily stick the updater script into the process that changes them. This was crucial to achieve the "no server" build: there's no actively running code, cron or server listening for changes. This solution only uses "compute" when you actually want it to update.

Run these commands in your music folder. They won't overwrite `index.html` or the updater script if you already have them.

## Windows installation (in PowerShell)

```
$tmp = Join-Path $env:TEMP "htmlusic_$(Get-Random)"
git clone --depth 1 https://github.com/praxham/htmlusic $tmp

foreach ($f in "index.html", "update-music.ps1") {
    if (-not (Test-Path $f)) { Copy-Item "$tmp\$f" . }
}
Remove-Item $tmp -Recurse -Force

.\update-music.ps1
```

## Linux/macOS installation

```
tmp=$(mktemp -d) && \
git clone --depth 1 https://github.com/praxham/htmlusic "$tmp" && \
for f in index.html update-music.sh; do [ -e "$f" ] || cp "$tmp/$f" .; done && \
rm -rf "$tmp" && \
bash update-music.sh
```

## Good to know

- **Folders:** the layout is `Artist/Album/songs`, as MusicBrainz Picard can arrange it. Songs at any other depth are skipped.
- **Names:** artist, album and song titles come from folder and file names, not from tags.
- **Covers:** an image in the album folder is used as the cover (`cover`, `front` or `folder` is preferred). If there is none and `ffmpeg` is installed, the updater saves the art embedded in a song as `cover.jpg` in that folder.
- **Formats:** MP3, M4A, FLAC, OGG, Opus, WAV and AAC files are listed. What actually plays depends on your browser.

## You might also like

- [HTREAML](https://github.com/praxham/htreaml) - my not-served Jellyfin alternative, for movies and series.
- [HTMLLERY](https://github.com/praxham/htmllery) - my not-served Immich alternative, for photos and videos.
