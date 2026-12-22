#!/usr/bin/env bash
# Writes all song and cover paths into the FILES array in index.html.
# Folder layout: Artist/Album/songs (MusicBrainz Picard style)
# Usage: bash update-music.sh   (keep this next to index.html)
set -euo pipefail
cd "$(dirname "$0")"

html=index.html
if ! grep -q 'MUSIC:START' "$html" || ! grep -q 'MUSIC:END' "$html"; then
  echo "Error: $html has no MUSIC markers." >&2
  exit 1
fi

# If an album has no image file, copy the art embedded in a song to cover.jpg.
# Needs ffmpeg; without it this step is skipped.
if command -v ffmpeg >/dev/null; then
  find . -mindepth 2 -maxdepth 2 -type d ! -path '*/.*' | while IFS= read -r album; do
    images=$(find "$album" -maxdepth 1 -type f \
      \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \))
    [[ -n "$images" ]] && continue

    for song in "$album"/*; do
      if ffmpeg -nostdin -v error -n -i "$song" -map 0:v:0 -frames:v 1 -c:v copy -update 1 \
        "$album/cover.jpg" 2>/dev/null; then
        break
      fi
    done
  done
fi

list=$(mktemp)
out=$(mktemp)
trap 'rm -f "$list" "$out"' EXIT

{
  echo '    const FILES = ['
  find . -mindepth 3 -maxdepth 3 -type f ! -path '*/.*' \
    \( -iname '*.mp3' -o -iname '*.m4a' -o -iname '*.flac' -o -iname '*.ogg' \
       -o -iname '*.opus' -o -iname '*.wav' -o -iname '*.aac' \
       -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \) |
    LC_ALL=C sort |
    sed -e 's|^\./||' -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/</\\u003c/g' -e 's/.*/      "&",/'
  echo '    ];'
} > "$list"

# Replace everything between the two markers with the new list.
awk -v list="$list" '
  /\/\* MUSIC:START \*\// && !done { print; while ((getline line < list) > 0) print line; skip = 1; next }
  /\/\* MUSIC:END \*\//   && skip  { skip = 0; done = 1 }
  !skip
' "$html" > "$out"

cat "$out" > "$html"
echo "Wrote $(($(wc -l < "$list") - 2)) files to $html"