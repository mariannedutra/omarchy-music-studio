# Your first beat in LMMS

A 4-bar lo-fi loop at 85 BPM with three layers: drums, electric piano chords and vinyl crackle.
It uses the samples from `./install.sh samples`.

![The finished loop in LMMS, with a bass line and the open hat from "Next ideas" added](images/lmms-first-beat.png)

## 0. Setup
- At the top of the window, change the **tempo** from 140 to **85** (drag the number down, or double-click and type).
- In the left sidebar, click the **home** icon and browse to `Music/Studio/Samples`. You drag sounds from here.

> ⚠️ **The most common pitfall.** LMMS has two grids that look alike. In the **Song Editor**, the big window, each cell
> is a **whole bar**, and clicking there creates *empty* patterns, so nothing plays. Drum steps go in the
> **Beat/Bassline Editor**, where each cell is one 16th-note step.

## 1. Drums (Beat/Bassline Editor)
1. Open the **Beat/Bassline Editor**: the grid-of-squares button in the top toolbar (second row, next to the piano),
   or double-click the "Beat/Bassline 0" track in the Song Editor.
2. Drag these files from `Drums/Studio-CC0-Machine-808ish` **into that window**. Each one becomes a row:
   - `BD_808ish_Long.wav` (kick)
   - `SD_808ish.wav` (snare)
   - `CH_808ish.wav` (closed hi-hat)
3. If there is a default "Kicker" row, remove it (right-click its name → remove).
4. Each row has 16 steps, which make one bar. Click to light them up:
   - **Kick:** 1, 8, 11. The slightly late kick gives the lo-fi swing.
   - **Snare:** 5, 13
   - **Hi-hat:** 1, 3, 5, 7, 9, 11, 13, 15
5. Press **play inside the editor** to listen. If the hat is too loud, turn down its row's volume knob.

## 2. Chords (electric piano)
1. In the left sidebar, open **Instrument plugins** and drag **SF2 Player** into the Song Editor. That creates a new track.
2. Click the track name to open the instrument. If it asks for a SoundFont, pick `Instruments/SoundFonts/FluidR3_GM.sf2`.
3. Choose the patch **Electric Piano 1** (bank 0, patch 4).
4. In the Song Editor, double-click that track's row at bar 1 to open the **Piano Roll**.
5. Draw the chords, each note about 2 bars long (click to place a note, then drag its right edge):
   - **Bars 1–2: Am7**: A3, C4, E4, G4
   - **Bars 3–4: Fmaj7**: F3, A3, C4, E4

## 3. Texture (vinyl)
1. Drag `Ambient/Studio-CC0-Textures/Vinyl_Crackle_20s.wav` onto an empty area of the Song Editor to create a sample track.
2. Move the block so it starts at bar 1.
3. Turn that track's volume way down, to about 30–40%. It should sit in the background.

## 4. Build the loop
1. In the Song Editor, click the **Beat/Bassline 0** row at bars 1, 2, 3 and 4. That puts the drums on all 4 bars.
2. Turn on **loop** in the Song Editor toolbar and set the markers on the timeline to cover bars 1–4.
3. Press **play** (Space) 🎧

## 5. Save and export
- `Ctrl+S`: LMMS opens in `~/Music/Studio/Projects/LMMS` already.
- *File → Export* to `~/Music/Studio/Exports/WAV`.

## Next ideas
- In the FX Mixer, add a reverb to the chords.
- Swap the kick for `BD_808ish_Sub_Distorted.wav`.
- Put `OH_808ish.wav` (open hat) on step 15 for a breath at the end of the bar.
- Load Surge XT or Vitalium through the **Carla Rack** instrument.
