# UI / modulation revision 03

Changes relative to UI02:

## Subdivision expansion

- Added **2**, **4**, and **64** subdivisions.
- Drop-down order is now: **2, 4, 6, 8, 12, 16, 18, 24, 32, 64**.
- The default remains **8**.
- Old UI01/UI02 saved states are migrated so their original 6..32 choices continue to load correctly after the new choices are inserted.
- Added `SubdivSmokeTest`, which exercises all 10 subdivision values against CutProc11, WarpCut and SQPusher.

## MAIN / MODULATION pages

- Added **MAIN** and **MODULATION** page buttons around the existing CutProc11 / WarpCut / SQPusher selector.
- MAIN retains the current LiveCut control layout.
- MODULATION contains three sub-pages: **LFOs**, **WANDER**, and **MATRIX**.

## Four LFOs

Each LFO has:

- Wave: Sine, Triangle, Saw Up, Saw Down, Square, S&H, Smooth Random
- Free rate: 0.01–20 Hz
- Tempo Sync: 1/1 through 1/64
- Phase: 0–360 degrees
- Bipolar / Unipolar mode
- Retrigger
- Fade-in: 0–10 seconds

Retrigger occurs on host transport start or incoming MIDI note-on when Retrig is enabled.

## Four Wander sources

Each Wander source has:

- Free rate: 0.005–2 Hz
- Tempo Sync periods: 1, 2, 4, 8, 16, 32, or 64 bars
- Feel: controls how far/erratically each new target moves
- Smooth: morphs from quicker changes toward smooth interpolation
- Range
- Bipolar / Unipolar mode
- Retrigger

## External modulation sources

The matrix also exposes:

- Mod Wheel / MIDI CC1
- Velocity
- Aftertouch / channel pressure
- Input Envelope follower

Because Mod Wheel, Velocity and Aftertouch require MIDI, the VST3 now declares MIDI input support.

## 16-slot matrix

Each slot has:

- Enable
- Source
- Destination
- Signed Depth from -100% to +100%

Routes are summed onto the parameter's base value in normalised space and clamped to the parameter range. A short destination smoothing stage reduces zippering while preserving the original knob/automation value as the base.

Available destinations include SubDiv, Fade, phrase/repeat ranges, Duty/Fill Duty, amplitude/pan/pitch ranges, all three cut-procedure probability controls, Activity, Crusher parameters and Comb feedback/delay parameters. Discrete on/off switches and CutProc selection are intentionally not matrix destinations in this revision.

## Real-time implementation notes

- Modulation APVTS parameter pointers are cached during processor construction; audio-thread modulation does not perform string-based APVTS lookups each block.
- The existing UI-size persistence from UI02 is retained unchanged.
- No original DSP source files were modified for the modulation system.
