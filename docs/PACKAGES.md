# Packages and decisions

Every package was checked against its source (`pacman -Si` for the official repos; the PKGBUILD read for the AUR)
before it went into `install.sh`. This page explains what is installed and what was left out on purpose.

## Starting point: Omarchy already has most of the audio stack

| Already on Omarchy | Notes |
|---|---|
| PipeWire + pipewire-pulse + WirePlumber | The only audio server. Nothing else is added |
| `pipewire-jack` | JACK apps (Ardour, Hydrogen, Carla...) talk to PipeWire. `install.sh` lists it just in case |
| `rtkit` | PipeWire gets a realtime thread. `realtime-privileges` adds rtprio 98 and unlimited memlock for your apps |
| gum, Flatpak (Flathub), yay | Used by the menu and the installer |

**No PipeWire or WirePlumber config file is created or changed.** The Studio/Desktop profiles are runtime metadata
(`pw-metadata`), so they are reversible and reset when PipeWire restarts.

## Why `update` comes first
Arch doesn't support partial upgrades. If the local package database is behind, installing single packages can
break things, and old versions may already be gone from the mirror (404s). So `install.sh` runs `omarchy-update`,
which takes a snapshot first.
If `omarchy-update` fails only because of an **unrelated AUR package**, installation continues, but only once
`checkupdates` confirms the official repos are fully in sync. Otherwise it stops.

## Official repositories

| Software | Package(s) | Format | Notes |
|---|---|---|---|
| Ardour 9 | `ardour`, `harvid` | LV2/VST3 host | harvid enables MP3 export and the video timeline |
| LMMS 1.2 | `lmms` | — | Doesn't load LV2 itself: use the **Carla Rack** instrument inside LMMS |
| Audacity | `audacity` | — | Editor, not a DAW |
| Surge XT | `surge-xt-vst3` | VST3 | No LV2 build on Arch; CLAP/standalone skipped to avoid duplicates |
| Vitalium | `distrho-ports-lv2` | LV2 | Vitalium is part of DISTRHO Ports. **There is no separate "vitalium" package** |
| Dexed | `dexed-vst3` | VST3 | No LV2 build on Arch |
| Cardinal | `cardinal-lv2` | LV2 | Standalone (137 MB) skipped; Carla hosts it |
| Hydrogen | `hydrogen` | — | |
| Guitarix | `guitarix` | — | Includes LV2 |
| sfizz | `sfizz-lv2` | LV2 | Player for the SFZ instruments |
| FluidSynth | `fluidsynth`, `soundfont-fluid` | — | FluidR3 GM |
| LSP Plugins | `lsp-plugins-lv2` | LV2 | |
| Calf | `calf` | LV2 | |
| Dragonfly Reverb | `dragonfly-reverb-lv2` | LV2 | |
| x42 | `x42-plugins-lv2` | LV2 | Meters, EQ, de-esser... |
| SuperCollider | `supercollider`, `sc3-plugins` | — | |
| Pure Data | `pd` | — | (there is no `puredata` package on Arch) |
| Carla | `carla` | — | Plugin host / rack |
| qpwgraph | `qpwgraph` | — | PipeWire patchbay |
| Realtime | `realtime-privileges` | — | `realtime` group |
| Utility | `sox` | — | Audio conversion; optional dependency of Sonic Pi |

Rule of thumb: **one format per plugin**. LV2 when it exists, VST3 only when it doesn't.

## AUR

| Package | Provenance | Decision |
|---|---|---|
| `airwindows-consolidated-git` | Builds from the official `baconpaul/airwin2rack` + `airwindows/airwindows` repos (MIT/GPL-3). Produces LV2/VST3/CLAP. During the build CMake also fetches JUCE, CPM.cmake and `free-audio/clap-juce-extensions`, all official projects | **Install** |
| `airwindows-consolidated-bin` | Points to a "rolling" release asset that upstream replaces on every build, so the download 404s after each update | Rejected |
| `sonic-pi` | Builds from the official `sonic-pi-net/sonic-pi` tarball + SuperSonic + Ableton Link (sha512 pinned). Ruby deps from the official repos, except `ruby-wavefile` (AUR, same maintainer, MIT) | **Install** (native first). Fallback: Flatpak `net.sonic_pi.SonicPi` |
| `zrythm` | Requires `carla-git`, which **conflicts** with official Carla | Rejected |
| `zrythm-bin` | Downloads a `.pkg.tar.zst` from a third-party GitHub repo, not an official release | Rejected (provenance) |

Note: yay downloads the sources for the whole batch before building, so one broken source cancels the others too.
If that happens, run `./install.sh aur` again after the AUR package is fixed.

## Flatpak

| App | Why |
|---|---|
| `org.zrythm.Zrythm` (Flathub, user) | The only clean option without conflicting with Carla. Costs ~1.2 GB (app + GNOME runtime). The sandbox **can't see** `/usr/lib/lv2` and only gets access to `~/Music/Studio`. For experimenting |

## Strudel

No package. You get the **web app** (`strudel.cc`, launcher "Strudel") and, optionally, a **local** copy with
`strudel-local`. That command clones the official `codeberg.org/uzu/strudel` repo (AGPL-3.0) and serves it on
`127.0.0.1:4321`. It needs about 1 GB and only installs when you first run it.

## Not installed: yabridge

yabridge is in the official repos, but it needs Wine plus 32-bit libraries (~1.5–3 GB), and every plugin here is
native Linux. If you ever need a Windows-only plugin:

```bash
sudo pacman -S yabridge yabridgectl wine-staging
yabridgectl add ~/.wine/drive_c/Program\ Files/Common\ Files/VST3
yabridgectl sync
```

## Wayland and plugin GUIs

LV2/VST3 plugin GUIs on Linux are X11 apps that run through **XWayland**, which Omarchy ships. No workaround is needed.
If a plugin window opens blank or tiny, see the troubleshooting table in [GUIDE.md](GUIDE.md).
