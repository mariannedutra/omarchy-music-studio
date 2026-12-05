#!/usr/bin/env bash
# fetch-library.sh — download the starter sound library for the studio.
# Every source was checked individually (see docs/SOUND-LIBRARY-LICENSES.md).
# Idempotent: skips what already exists. No sudo needed.
#
# Usage: fetch-library.sh [--list] [name ...]
set -euo pipefail

S="${STUDIO_DIR:-$HOME/Music/Studio}"
SFZ="$S/Instruments/SFZ"
SAM="$S/Samples"
TMP="$(mktemp -d "${XDG_CACHE_HOME:-$HOME/.cache}/studio-fetch.XXXXXX")"
trap 'chmod -R u+w "$TMP" 2>/dev/null; rm -rf "$TMP"' EXIT

log() { printf '\033[1;36m==>\033[0m %s\n' "$*"; }

# Shallow clone (no history) of a GitHub repository, optionally sparse.
# git_get <repo> <dest> [branch] [sparse patterns (no-cone)...]
git_get() {
  local repo="$1" dest="$2" branch="${3:-}"; shift 3 || shift $#
  if [[ -d "$dest" ]]; then log "already there: $dest"; return; fi
  log "downloading $repo → $dest"
  local args=(--depth 1 --filter=blob:none)
  [[ -n "$branch" ]] && args+=(--branch "$branch")
  if (( $# )); then
    git clone "${args[@]}" --no-checkout "https://github.com/$repo.git" "$dest"
    git -C "$dest" sparse-checkout set --no-cone "$@"
    git -C "$dest" checkout
  else
    git clone "${args[@]}" "https://github.com/$repo.git" "$dest"
  fi
  rm -rf "$dest/.git"   # files only; about half the space
}

# Kenney CC0 packs through the site's official flow ("Continue without donating").
kenney_get() {
  local slug="$1" dest="$2"
  if [[ -d "$dest" ]]; then log "already there: $dest"; return; fi
  log "downloading Kenney $slug → $dest"
  local id url cj="$TMP/kenney.cookies"
  id=$(printf 'assets/%s' "$slug" | od -An -tx1 | tr -d ' \n')
  curl -fsS -c "$cj" -b "$cj" -A "Mozilla/5.0" "https://kenney.nl/assets/$slug" -o /dev/null
  url=$(curl -fsS -c "$cj" -b "$cj" -A "Mozilla/5.0" -H "Referer: https://kenney.nl/assets/$slug" \
        "https://kenney.nl/download-link/$id" | python3 -I -c 'import sys,json;print(json.load(sys.stdin)["url"])')
  curl -fsSL -A "Mozilla/5.0" -o "$TMP/$slug.zip" "$url"
  mkdir -p "$TMP/x-$slug" && bsdtar -xf "$TMP/$slug.zip" -C "$TMP/x-$slug"
  chmod -R u+w "$TMP/x-$slug"
  mkdir -p "$dest" && cp -r "$TMP/x-$slug"/. "$dest"/
}

declare -A JOBS=(
  # SFZ instruments (Instruments/SFZ)
  [vsco2ce]="git_get sgossner/VSCO-2-CE '$SFZ/VSCO-2-CE' SFZ '/*' '!/VSCO 1 Percussion/' '!/Miscellania Raw/'"
  [osiris-piano]="git_get sfzinstruments/Osiris_Piano '$SFZ/Osiris-Piano' ''"
  [jrhodes]="git_get sfzinstruments/jlearman.jRhodes3c '$SFZ/jRhodes3c' ''"
  [big-rusty-drums]="git_get sfzinstruments/karoryfer.big-rusty-drums '$SFZ/Karoryfer-Big-Rusty-Drums' ''"
  [growlybass]="git_get sfzinstruments/karoryfer.growlybass '$SFZ/Karoryfer-Growlybass' ''"
  [caveman-cosmonaut]="git_get sfzinstruments/karoryfer.caveman-cosmonaut '$SFZ/Karoryfer-Caveman-Cosmonaut' ''"
  [body-percussion]="git_get sfzinstruments/body_percussion '$SFZ/Body-Percussion' ''"
  # Raw samples (Samples/)
  [vcsl-tx81z]="git_get sgossner/VCSL '$SAM/Loops/VCSL-TX81Z' '' '/LICENSE' '/README.md' '/Electrophones/TX81Z/'"
  [vcsl-plucked]="git_get sgossner/VCSL '$SAM/Percussion/VCSL-Plucked-Idiophones' '' '/LICENSE' '/README.md' '/Idiophones/Plucked Idiophones/'"
  [kenney-impact]="kenney_get impact-sounds '$SAM/Foley/Kenney-Impact-Sounds'"
  [kenney-scifi]="kenney_get sci-fi-sounds '$SAM/Foley/Kenney-SciFi-Sounds'"
  [kenney-rpg]="kenney_get rpg-audio '$SAM/Foley/Kenney-RPG-Audio'"
  [kenney-interface]="kenney_get interface-sounds '$SAM/Foley/Kenney-Interface-Sounds'"
)
ORDER=(osiris-piano jrhodes growlybass caveman-cosmonaut body-percussion big-rusty-drums
       vcsl-tx81z vcsl-plucked kenney-impact kenney-scifi kenney-rpg kenney-interface vsco2ce)

if [[ "${1:-}" == "--list" ]]; then printf '%s\n' "${ORDER[@]}"; exit 0; fi
sel=("$@"); (( ${#sel[@]} )) || sel=("${ORDER[@]}")

mkdir -p "$SFZ" "$SAM"/{Foley,Loops,Percussion}
failed=()
for j in "${sel[@]}"; do
  [[ -n "${JOBS[$j]:-}" ]] || { echo "unknown: $j"; failed+=("$j"); continue; }
  eval "${JOBS[$j]}" || { echo "FAILED: $j"; failed+=("$j"); }
done

# FluidR3 GM comes from the official soundfont-fluid package: just a link, no copy.
if [[ -f /usr/share/soundfonts/FluidR3_GM.sf2 ]]; then
  mkdir -p "$S/Instruments/SoundFonts"
  ln -sfn /usr/share/soundfonts/FluidR3_GM.sf2 "$S/Instruments/SoundFonts/FluidR3_GM.sf2"
fi

du -sh "$SFZ" "$SAM" 2>/dev/null || true
if (( ${#failed[@]} )); then echo "Failures: ${failed[*]}"; exit 1; fi
log "library complete"
