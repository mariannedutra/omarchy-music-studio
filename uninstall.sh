#!/usr/bin/env bash
# uninstall.sh — undo what `install.sh integrate` did: commands, launcher, keybindings.
# Your projects, samples and recordings in ~/Music/Studio are NEVER touched.
# Packages are not removed automatically; the command to remove them is printed at the end.
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

for c in music-studio studio-mode studio-diag strudel-local; do
  dst="$HOME/.local/bin/$c"
  if [[ -L "$dst" && "$(readlink -f "$dst")" == "$REPO/bin/$c" ]]; then rm "$dst"; echo "✔ removed ~/.local/bin/$c"; fi
done

rm -f "$HOME/.local/share/applications/music-studio.desktop" && echo "✔ removed the Music Studio launcher"

for f in "$HOME/.config/hypr/bindings.lua" "$HOME/.config/hypr/bindings.conf"; do
  [[ -f "$f" ]] && grep -q '>>> omarchy-music-studio >>>' "$f" || continue
  cp -a "$f" "$f.bak.$(date +%s)"
  sed -i '/>>> omarchy-music-studio >>>/,/<<< omarchy-music-studio <<</d' "$f"
  echo "✔ removed keybindings from $f (backup next to it)"
done

# Back to the Desktop audio profile, in case Studio was on.
command -v pw-metadata >/dev/null && "$REPO/bin/studio-mode" desktop >/dev/null 2>&1 || true

cat <<'EOF'

Left in place (remove by hand if you want):
  ~/Music/Studio            your projects, samples and instruments
  ~/.lmmsrc.xml             LMMS settings
  Strudel launcher          omarchy-webapp-remove Strudel

Remove the packages:
  sudo pacman -Rns ardour harvid lmms surge-xt-vst3 distrho-ports-lv2 dexed-vst3 cardinal-lv2 hydrogen \
    guitarix sfizz-lv2 soundfont-fluid lsp-plugins-lv2 calf dragonfly-reverb-lv2 x42-plugins-lv2 \
    supercollider sc3-plugins pd carla qpwgraph realtime-privileges
  yay -Rns airwindows-consolidated-git sonic-pi ruby-wavefile
  flatpak uninstall --user org.zrythm.Zrythm
(audacity, fluidsynth, sox and pipewire-jack may be used by other apps; keep them unless you know.)
EOF
