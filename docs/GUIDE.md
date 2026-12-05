# Guide

```
~/Music/Studio/
├── Projects/{Ardour,LMMS,Experiments}   sessions
├── Samples/{Drums,Percussion,Loops,Foley,Ambient}
├── Instruments/{SoundFonts,SFZ}         instruments for sfizz / FluidSynth
├── Presets/  Recordings/
├── Exports/{WAV,FLAC,MP3,Stems}         final output
└── LiveCoding/{Strudel,SonicPi,SuperCollider,PureData}
```

## First run of Ardour

1. Open Ardour from the launcher (`Super+Space`) or the menu (`Super+Ctrl+M`).
2. In the setup wizard:
   - Default session folder: `~/Music/Studio/Projects/Ardour`
   - Sample library: `~/Music/Studio/Samples/Ardour`, or `~/Music/Studio/Samples` to browse the whole library
   - Audio System: **JACK/PipeWire**, not "ALSA". 48000 Hz, buffer 256.
3. **VST3 plugins need a scan.** LV2 plugins (Vitalium, LSP, Calf...) show up right away. Surge XT, Dexed and
   Airwindows are VST3: open *Window → Plugin Manager*, click **Scan for Plugins**, and turn on scanning at startup.
4. Quick test: create a session, add a MIDI track (`Ctrl+Shift+N`) with **ACE Reasonable Synth** or Surge XT, then
   open the virtual keyboard (`Alt+K`).

## Audio profiles

| Profile | When | Command |
|---|---|---|
| **Desktop** (default) | Coding, video, OBS, video editors, calls | `studio-mode desktop` |
| **Studio** | Playing virtual instruments, recording with monitoring | `studio-mode studio` (256) · `studio 128` · `studio 512` |

`Super+Ctrl+Alt+M` toggles between them. OBS and the browser keep working in Studio mode; they just use smaller buffers,
at a slightly higher CPU cost. Latency at 48 kHz: 128 = 2.7 ms · 256 = 5.3 ms · 512 = 10.7 ms per buffer.

## Routing

Everything goes through PipeWire. JACK apps (Ardour, Hydrogen, Carla, SuperCollider, LMMS) appear in **qpwgraph**
(`Super+Shift+Ctrl+M`) next to your mic, OBS, the browser and any other app.
- Ardour into OBS: in qpwgraph, connect `ardour:Master/out` to OBS's input, or just capture the default output in OBS.
- Save connection layouts in qpwgraph (*Patchbay → Save*) to `~/Music/Studio/Presets/`.

## Workflows

### Beats / lo-fi (LMMS or Ardour)
- Drums: **Hydrogen** (bundled kits), sfizz with `Instruments/SFZ/Karoryfer-Big-Rusty-Drums`, or drop the one-shots from
  `Samples/Drums/Studio-CC0-Machine-808ish` into LMMS's Beat/Bassline Editor. See [FIRST-BEAT-LMMS.md](FIRST-BEAT-LMMS.md).
- Keys: sfizz with `SFZ/jRhodes3c` (Rhodes) or `SFZ/Osiris-Piano`.
- Texture: `Samples/Ambient/Studio-CC0-Textures/Vinyl_Crackle_20s.wav` plus LSP/Calf (compressor, saturation, filter).
- **LMMS with LV2/VST3 plugins:** LMMS doesn't load LV2 itself. Add the **Carla Rack** instrument to a track and load
  Surge XT, Vitalium, Dexed or sfizz inside it.

### Electronic / synthwave
- Synths: **Surge XT** (VST3), **Vitalium** (LV2), **Dexed** (FM/DX7), **Cardinal** (modular).
- Drums: `Studio-CC0-Machine-909ish`, `Loops/Studio-CC0-Synthwave-FX/Gated_Snare.wav`.
- Big reverb: **Dragonfly Hall/Plate**. Sidechain: LSP Sidechain Compressor.

### Recording vocals / instruments (Ardour)
- Use the **Studio 256** profile to monitor without noticeable delay.
- Record at 48 kHz / 24 bit, with peaks around −12 dBFS.
- Guitar: **Guitarix** (amp + effects, as LV2 in Ardour or standalone).
- Suggested vocal chain: LSP Gate → LSP Parametric EQ → LSP Compressor → de-esser (x42 or LSP) → Dragonfly Plate on a bus.

### Film score
- Orchestra: `SFZ/VSCO-2-CE` in sfizz, one `.sfz` per track (`ViolinEnsSusVib.sfz`, `CelloEnsSusVib.sfz`, `FHornSus.sfz`,
  `Timpani.sfz`...). The `*-KS.sfz` files have articulation key-switches.
- Ambience: `Samples/Ambient`. Risers and booms: `Loops/Studio-CC0-Synthwave-FX`. Foley: `Samples/Foley`.
- Sync to picture: Ardour → *Session → Open Video* (harvid is installed).

### Mixing and mastering
- Master bus: LSP Parametric EQ → LSP Multiband Compressor → LSP Limiter. Meters: **x42 Meters** (EBU R128).
- Video targets: YouTube ≈ −14 LUFS integrated, true peak ≤ −1 dBTP.
- Airwindows Consolidated: one plugin holding hundreds of algorithms (console, saturation, tape).

### Exporting
Ardour → *Session → Export* to `Exports/WAV`, `Exports/FLAC` or `Exports/MP3`, with stems per track or bus in `Exports/Stems`.
For video editors, use **WAV 48 kHz / 24 bit**, the same rate as the timeline.

### Live coding
| Tool | Open | Starter files |
|---|---|---|
| Strudel | menu → Strudel (browser or local) | `LiveCoding/Strudel/*.js` (paste, then Ctrl+Enter) |
| Sonic Pi | menu → Sonic Pi | `LiveCoding/SonicPi/*.rb` (uses the studio samples) |
| SuperCollider | menu → SuperCollider (`scide`) | `LiveCoding/SuperCollider/*.scd` |
| Pure Data | menu (or `pd`) | `LiveCoding/PureData/*.pd` (DSP on: Ctrl+/) |

To record live coding, route the output into Ardour with qpwgraph, or use `s.record` (SuperCollider) or the Rec button
(Sonic Pi) and save to `Recordings/`.

## Growing the library
`scripts/fetch-library.sh --list` shows the available items. `scripts/gen-cc0-samples.py --seed N` regenerates the
synthesized samples with a different variation. Before adding any sound, record its license in
[SOUND-LIBRARY-LICENSES.md](SOUND-LIBRARY-LICENSES.md).

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| Ardour "can't find JACK" | Pick the JACK backend; PipeWire provides it (`pipewire-jack`). `studio-diag` should show "JACK via pipewire-jack" |
| All system audio disappears when Ardour opens | The ALSA backend is selected, and it takes the device exclusively. Switch to JACK |
| Surge XT / Dexed missing in Ardour | They're VST3: *Window → Plugin Manager → Scan for Plugins* |
| LMMS plays nothing | Patterns created by clicking in the **Song Editor** are empty: in that grid each cell is a whole bar. Program drums in the Beat/Bassline Editor (see [FIRST-BEAT-LMMS.md](FIRST-BEAT-LMMS.md)) |
| Clicks / xruns | `studio-mode studio 512`; close heavy plugins; check `studio-diag` (realtime group) |
| Plugin window blank or tiny (XWayland) | Close and reopen the GUI. In Ardour, use the generic GUI (right-click → *Edit with generic controls*) |
| Zrythm doesn't see my plugins | Expected: the Flatpak sandbox can't see `/usr/lib/lv2`. Use Ardour or Carla for serious work |
| Sonic Pi is silent | It starts its own scsynth over JACK. Check in qpwgraph that `SuperCollider` → output is connected |
| MIDI controller missing | Plug it in, run `studio-diag` (MIDI section) and connect its ports in qpwgraph |
| Odd audio in OBS or a video editor while in Studio mode | `studio-mode desktop` |
