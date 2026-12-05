#!/usr/bin/env bash
# install.sh — set up a music production workstation on Omarchy.
# Run it in YOUR terminal (it asks for your sudo password):  ./install.sh
#
# Steps (run all of them, or any subset, in this order):
#   update     full system update with omarchy-update (snapshot first). Installing packages on an
#              outdated package database would be a partial upgrade, which Arch does not support.
#   packages   official repository packages (DAWs, synths, effects, live coding, routing)
#   realtime   add your user to the `realtime` group (realtime-privileges)
#   aur        AUR packages: airwindows-consolidated-git, sonic-pi (review the PKGBUILDs yay shows)
#   flatpak    Zrythm from Flathub (the AUR build needs carla-git, which conflicts with official Carla)
#   integrate  ~/Music/Studio folders, commands in ~/.local/bin, launcher, keybindings, LMMS config
#   library    download the free sound library (CC0 / permissive, see docs/SOUND-LIBRARY-LICENSES.md)
#   samples    synthesize the original CC0 drum kits, textures and loops
#   verify     check that everything is in place
#
#   ./install.sh                     everything
#   ./install.sh integrate samples   just those steps
#
# Environment: STUDIO_DIR (default ~/Music/Studio) is where projects, samples and instruments live.
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
S="${STUDIO_DIR:-$HOME/Music/Studio}"

# ---------- Official repositories -----------------------------------------------
# One format per plugin, no duplicates: LV2 is the default (Ardour, Carla, LMMS via Carla);
# VST3 only where there is no LV2 build (Surge XT, Dexed). Standalones skipped (Carla hosts them).
REPO_PKGS=(
  # DAWs
  ardour harvid                 # harvid: MP3 export and video timeline in Ardour
  lmms
  audacity
  # Instruments
  surge-xt-vst3                 # pulls surge-xt-common (wavetables + ~2000 presets)
  distrho-ports-lv2             # includes Vitalium (open source fork of Vital)
  dexed-vst3
  cardinal-lv2
  hydrogen
  guitarix
  sfizz-lv2
  fluidsynth soundfont-fluid    # FluidR3 GM (MIT)
  # Mixing / mastering
  lsp-plugins-lv2
  calf
  dragonfly-reverb-lv2
  x42-plugins-lv2
  # Live coding
  supercollider sc3-plugins
  pd
  # Audio plumbing (PipeWire, WirePlumber and pipewire-jack ship with Omarchy)
  pipewire-jack
  carla
  qpwgraph
  realtime-privileges
  sox
)

AUR_PKGS=(
  airwindows-consolidated-git   # builds from the official baconpaul/airwin2rack + airwindows/airwindows repos
  sonic-pi                      # builds from the official release tarball (+ ruby-wavefile from the AUR)
)

FLATPAKS=(org.zrythm.Zrythm)

COMMANDS=(music-studio studio-mode studio-diag strudel-local)

# Keybindings: combo (modifiers + key) | description | command
BINDINGS=(
  "SUPER CTRL|M|Music Studio|omarchy-launch-or-focus-tui music-studio"
  "SUPER SHIFT CTRL|M|Audio routing (qpwgraph)|qpwgraph"
  "SUPER CTRL ALT|M|Toggle Studio/Desktop audio profile|studio-mode toggle"
)
MARK_BEGIN=">>> omarchy-music-studio >>>"
MARK_END="<<< omarchy-music-studio <<<"

step() { printf '\n\033[1;35m### %s\033[0m\n' "$*"; }
info() { printf '  %s\n' "$*"; }

# Number of pending official-repo updates (checkupdates uses a temporary database and does not
# touch the system one). Prints the number, or "error".
pending_repo_updates() {
  local out rc=0
  out=$(checkupdates 2>/dev/null) || rc=$?
  case $rc in
    0) printf '%s\n' "$out" | grep -c . ;;
    2) echo 0 ;;
    *) echo error ;;
  esac
}

reboot_needed() {  # installed kernel ≠ running kernel
  pacman -Qq linux-omarchy >/dev/null 2>&1 || return 1
  local ver; ver=$(pacman -Q linux-omarchy | awk '{print $2}' | sed 's/^[0-9]*://')
  [[ "$(uname -r)" != "${ver}-omarchy" ]]
}

do_update() {
  step "Full system update (omarchy-update)"
  local n; n=$(pending_repo_updates)
  if [[ "$n" == 0 ]]; then
    info "System already in sync with the official repositories."
  else
    # Don't abort if omarchy-update fails: it also updates unrelated AUR packages (for example a
    # -bin package whose download vanished). What matters is the check below.
    omarchy-update || info "⚠ omarchy-update exited with an error; checking whether the official repos are up to date..."
    n=$(pending_repo_updates)
    if [[ "$n" != 0 ]]; then
      info "✘ Official updates still pending ($n). Installing now would be a partial upgrade."
      info "  Fix the omarchy-update error and run again."
      exit 1
    fi
    info "✔ Official repositories up to date. Remaining failures, if any, are AUR packages outside the studio."
  fi
  if reboot_needed; then
    info "⚠ New kernel installed ($(pacman -Q linux-omarchy | awk '{print $2}')), running $(uname -r)."
    info "  You can keep going; reboot at the end."
  fi
}

do_packages() {
  step "Official packages"
  for p in "${REPO_PKGS[@]}"; do
    pacman -Si "$p" >/dev/null || { info "Package not found: $p"; exit 1; }
  done
  sudo pacman -S --needed "${REPO_PKGS[@]}"
}

do_realtime() {
  step "Realtime permissions"
  if id -nG "$USER" | grep -qw realtime; then
    info "Already in the realtime group."
  else
    sudo gpasswd -a "$USER" realtime
    info "Added to the realtime group — log out and back in for it to take effect."
  fi
}

do_aur() {
  step "AUR"
  command -v yay >/dev/null || { info "yay not found (it ships with Omarchy)."; exit 1; }
  # yay shows the PKGBUILD/diff before building; review it before accepting.
  yay -S --needed "${AUR_PKGS[@]}"
}

do_flatpak() {
  step "Flatpak (user install)"
  flatpak install --user -y flathub "${FLATPAKS[@]}"
  # Let Zrythm see the projects folder and the sample library.
  flatpak override --user --filesystem="$S" org.zrythm.Zrythm
}

# --- integrate -------------------------------------------------------------------
link_commands() {
  mkdir -p "$HOME/.local/bin"
  for c in "${COMMANDS[@]}"; do
    local dst="$HOME/.local/bin/$c"
    if [[ -e "$dst" && ! -L "$dst" ]]; then
      info "! $dst exists and is not a link; left alone"
      continue
    fi
    ln -sfn "$REPO/bin/$c" "$dst"
    info "✔ ~/.local/bin/$c → bin/$c"
  done
}

install_launcher() {
  local dir="$HOME/.local/share/applications"
  mkdir -p "$dir"
  install -m 644 "$REPO/share/music-studio.desktop" "$dir/music-studio.desktop"
  info "✔ launcher: Music Studio"
  if [[ -f "$dir/Strudel.desktop" ]]; then
    info "✔ launcher: Strudel (already there)"
  elif command -v omarchy-webapp-install >/dev/null; then
    omarchy-webapp-install "Strudel" "https://strudel.cc/" "https://strudel.cc/icons/strudel_icon.png" >/dev/null \
      && info "✔ launcher: Strudel (web app)" || info "! could not create the Strudel web app"
  fi
}

# Is this combo already bound to something else? Uses Omarchy's own keybinding listing.
combo_taken() {  # combo_taken "<MODS>" <KEY> <description>
  local mods="$1" key="$2" desc="$3"
  command -v omarchy >/dev/null || return 1
  omarchy menu keybindings --print 2>/dev/null | awk -v want="$mods" -v key="$key" -v desc="$desc" '
    function norm(s,   a, n, i, j, t) { n = split(s, a, " "); for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (a[j] < a[i]) { t = a[i]; a[i] = a[j]; a[j] = t }; s = ""; for (i = 1; i <= n; i++) s = s a[i] " "; return s }
    { split($0, lr, "→"); split(lr[1], c, "+"); m = c[1]; k = c[2]; gsub(/ /, "", k); d = lr[2]; sub(/^ +/, "", d); sub(/ +$/, "", d)
      if (norm(m) == norm(want) && k == key && d != desc) found = 1 }
    END { exit !found }'
}

install_bindings() {
  local lua="$HOME/.config/hypr/bindings.lua" conf="$HOME/.config/hypr/bindings.conf" file kind
  if [[ -f "$lua" ]]; then file=$lua; kind=lua
  elif [[ -f "$conf" ]]; then file=$conf; kind=conf
  else info "! no ~/.config/hypr/bindings.lua or bindings.conf found; skipping keybindings"; return; fi

  if grep -qF "$MARK_BEGIN" "$file" || grep -q 'omarchy-launch-or-focus-tui music-studio' "$file"; then
    info "✔ keybindings already present in $file"; return
  fi

  local block=() b mods key desc cmd skipped=0
  for b in "${BINDINGS[@]}"; do
    IFS='|' read -r mods key desc cmd <<<"$b"
    if combo_taken "$mods" "$key" "$desc"; then
      info "! ${mods// / + } + $key is already in use; not binding \"$desc\""; skipped=1; continue
    fi
    if [[ $kind == lua ]]; then
      local lmods="${mods// / + }"
      if [[ $cmd == qpwgraph ]]; then block+=("o.bind(\"$lmods + $key\", \"$desc\", { launch = \"$cmd\" })")
      else block+=("o.bind(\"$lmods + $key\", \"$desc\", \"$cmd\")"); fi
    else
      block+=("bindd = $mods, $key, $desc, exec, $cmd")
    fi
  done
  (( ${#block[@]} )) || return 0

  local c="#"; [[ $kind == lua ]] && c="--"
  cp -a "$file" "$file.bak.$(date +%s)"
  { echo; echo "$c $MARK_BEGIN"; printf '%s\n' "${block[@]}"; echo "$c $MARK_END"; } >>"$file"
  info "✔ keybindings added to $file (backup next to it)"
  (( skipped )) && info "  Pick other keys for the skipped ones by editing that block." || true
}

configure_lmms() {
  local rc="$HOME/.lmmsrc.xml"
  if [[ -f "$rc" ]]; then info "✔ ~/.lmmsrc.xml already exists; left alone"; return; fi
  sed -e "s|@STUDIO@|$S|g" -e "s|@HOME@|$HOME|g" "$REPO/share/lmmsrc.xml.in" >"$rc"
  info "✔ LMMS configured (JACK backend, FluidR3 SoundFont, working folder in $S/Projects/LMMS)"
}

do_integrate() {
  step "Integration with Omarchy"
  mkdir -p "$S"/{Projects/{Ardour,LMMS,Experiments},Samples/{Drums,Percussion,Loops,Foley,Ambient}} \
           "$S"/{Instruments/{SoundFonts,SFZ},Presets,Recordings,Exports/{WAV,FLAC,MP3,Stems}}
  info "✔ folders in $S"
  local d
  for d in "$REPO"/examples/live-coding/*/; do
    mkdir -p "$S/LiveCoding/$(basename "$d")"
    cp -n "$d"* "$S/LiveCoding/$(basename "$d")/" 2>/dev/null || true
  done
  info "✔ live coding examples in $S/LiveCoding (existing files kept)"
  if [[ -f /usr/share/soundfonts/FluidR3_GM.sf2 ]]; then
    ln -sfn /usr/share/soundfonts/FluidR3_GM.sf2 "$S/Instruments/SoundFonts/FluidR3_GM.sf2"
  fi
  link_commands
  install_launcher
  install_bindings
  configure_lmms
}

do_library() {
  step "Sound library"
  STUDIO_DIR="$S" "$REPO/scripts/fetch-library.sh"
}

do_samples() {
  step "Original CC0 samples"
  python3 -I "$REPO/scripts/gen-cc0-samples.py" --out "$S/Samples"
}

do_verify() {
  step "Verify"
  local miss=() p f
  for p in "${REPO_PKGS[@]}" "${AUR_PKGS[@]}"; do pacman -Qq "$p" >/dev/null 2>&1 || miss+=("$p"); done
  for f in "${FLATPAKS[@]}"; do flatpak info --user "$f" >/dev/null 2>&1 || miss+=("flatpak:$f"); done
  if (( ${#miss[@]} )); then info "✘ Missing: ${miss[*]}"; else info "✔ All studio packages installed."; fi
  getent group realtime | grep -qw "$USER" && info "✔ User in the realtime group" || info "✘ User not in the realtime group"
  for p in "${COMMANDS[@]}"; do command -v "$p" >/dev/null || info "✘ $p not on PATH (run: install.sh integrate)"; done
  reboot_needed && info "⚠ Reboot to use the new kernel." || true
  (( ${#miss[@]} == 0 ))
}

usage() { sed -n '2,23p' "$0"; }

(( $# )) || set -- all
for s in "$@"; do
  case "$s" in
    update)    do_update ;;
    packages)  do_packages ;;
    realtime)  do_realtime ;;
    aur)       do_aur ;;
    flatpak)   do_flatpak ;;
    integrate) do_integrate ;;
    library)   do_library ;;
    samples)   do_samples ;;
    verify)    do_verify ;;
    all)       do_update; do_packages; do_realtime; do_aur; do_flatpak; do_integrate; do_library; do_samples
               do_verify || true
               step "Done. Reboot (or log out and back in, for the realtime group), then press Super+Ctrl+M" ;;
    -h|--help|help) usage ;;
    *) usage; exit 2 ;;
  esac
done
