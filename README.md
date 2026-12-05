# Omarchy Music Studio

![Omarchy Music Studio](docs/images/banner.png)

Turn an [Omarchy](https://omarchy.org) machine into a music production workstation: DAWs, synths, effects,
live coding, a free sound library you can use in monetized videos, low-latency audio profiles and a
keyboard-driven menu. All of it runs on Omarchy's PipeWire, with no extra audio server and no config files
rewritten.

🇧🇷 [Leia em português](README.pt-BR.md)

<p align="center"><img src="docs/images/menu.png" alt="The music-studio menu (Super+Ctrl+M)" width="640"></p>

## Why this exists

I wanted to try making music, and before buying anything I went looking for what open-source and free software
already offers. There was a lot: full DAWs, serious synths and effects, live-coding environments, and gigabytes of
sounds with licenses that let you publish what you make. What was missing was a way to put it all together on Omarchy
that just works, without fighting the audio stack. This repo turns that research into a single install.

It is meant for two kinds of people:

- **If you want to experiment:** open the menu, pick an app and follow the [first-beat tutorial](docs/FIRST-BEAT-LMMS.md),
  or type a pattern in Strudel and hear it right away. There is nothing to buy and no account to create.
- **If you want to produce:** Ardour for recording and mixing, a low-latency audio profile, realtime permissions,
  a sound library you can use in monetized videos, and folders already set up for projects and exports.

**Built to work with AI agents.** Everything here is plain text and runs from the command line. The install steps
can run one at a time, an agent can read the output of `studio-diag`, and an agent can write the project formats:
LMMS `.mmp` XML, MIDI files, Ardour Lua scripts, and code for Strudel, Sonic Pi and SuperCollider. You can ask a
coding agent such as Claude Code to check your setup, fix a routing problem, program a drum pattern or start a
project, and it has everything it needs. This studio was built that way.

## What you get

| | |
|---|---|
| **DAWs** | Ardour 9, LMMS, Zrythm (Flatpak), Audacity |
| **Instruments** | Surge XT, Vitalium, Dexed, Cardinal, Hydrogen, Guitarix, sfizz, FluidSynth |
| **Effects** | LSP, Calf, Dragonfly Reverb, x42, Airwindows Consolidated |
| **Live coding** | Sonic Pi, Strudel (web or local), SuperCollider, Pure Data, with starter examples |
| **Routing** | Carla, qpwgraph. Every JACK app sits on PipeWire next to OBS, the browser and your mic |
| **Sounds** | ~4 GB of CC0 / permissive instruments and samples, plus original drum kits, textures and loops synthesized locally. [Licenses](docs/SOUND-LIBRARY-LICENSES.md) |
| **Omarchy integration** | `music-studio` menu, launcher, keybindings, realtime permissions, `studio-mode` and `studio-diag` |

## How it fits together

![Audio routing: apps → PipeWire → outputs](docs/images/routing.png)

Every app talks to the PipeWire that already runs on Omarchy, through its JACK or Pulse API. `studio-mode` only changes the buffer size at runtime, so you can always switch back.

## Install

```bash
git clone https://github.com/mariannedutra/omarchy-music-studio.git ~/Projects/omarchy-music-studio
cd ~/Projects/omarchy-music-studio
./install.sh
```

Then **reboot**, or log out and back in, so the `realtime` group takes effect. Run `studio-diag`: every line
should show ✔.

<details><summary>What <code>studio-diag</code> looks like</summary>

![studio-diag output](docs/images/studio-diag.png)

</details>

`install.sh` runs these steps in order, and you can run any of them on its own:

| Step | What it does | sudo |
|---|---|---|
| `update` | Full `omarchy-update` first, because installing on an outdated package database is a partial upgrade | yes |
| `packages` | Official repo packages ([why each one](docs/PACKAGES.md)) | yes |
| `realtime` | Adds you to the `realtime` group | yes |
| `aur` | `airwindows-consolidated-git`, `sonic-pi` (review the PKGBUILDs yay shows you) | yes |
| `flatpak` | Zrythm (user install) | no |
| `integrate` | `~/Music/Studio` folders, commands, launcher, keybindings, LMMS config | no |
| `library` | Downloads the sound library from the original sources | no |
| `samples` | Synthesizes the CC0 drum kits, textures and loops | no |
| `verify` | Checks everything | no |

```bash
./install.sh integrate samples   # just the Omarchy integration and the generated samples, no packages
```

Your files go in `~/Music/Studio`. Set `STUDIO_DIR` to use another folder.

## Daily use

| Keys | Command | |
|---|---|---|
| `Super+Ctrl+M` | `music-studio` | Menu with everything |
| `Super+Ctrl+Alt+M` | `studio-mode toggle` | Switch between the Studio and Desktop audio profiles |
| `Super+Shift+Ctrl+M` | `qpwgraph` | Audio/MIDI routing |
| | `studio-diag` | Check the audio setup |

If one of these key combos is already taken on your machine, the installer skips it and tells you.

**Audio profiles.** *Desktop* is the default, a dynamic buffer that suits calls, OBS and video editing. *Studio*
fixes the buffer at 256 samples @ 48 kHz (≈ 5.3 ms) for playing virtual instruments and monitoring while you
record. Nothing is written to disk: restarting PipeWire brings back Desktop. Find your machine's lowest stable
buffer with `studio-mode test 20` while a real project plays.

## Docs

- [Guide](docs/GUIDE.md): first Ardour setup, workflows (beats, synthwave, recording, film score, mixing), troubleshooting
- [Your first beat in LMMS](docs/FIRST-BEAT-LMMS.md): a three-layer loop, step by step

  ![The first-beat loop in LMMS](docs/images/lmms-first-beat.png)

- [Packages and decisions](docs/PACKAGES.md): what is installed, from where, and what was left out on purpose
- [Sound library licenses](docs/SOUND-LIBRARY-LICENSES.md)

## Uninstall

```bash
./uninstall.sh
```

This removes the commands, launcher and keybindings, and prints the command to remove the packages.
`~/Music/Studio` is never touched.

## License

The code and docs are [MIT](LICENSE). The generated `Studio-CC0-*` samples are CC0. Each downloaded library keeps
its own license; see [SOUND-LIBRARY-LICENSES.md](docs/SOUND-LIBRARY-LICENSES.md).
