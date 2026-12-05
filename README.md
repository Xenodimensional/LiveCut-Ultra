# LiveCut Ultra

Xenodimensional's beat-slicer, built from the latest LiveCut work (LiveCutEnhanced-PR, commit 6ae52f3,
"Add modulation system and UI enhancements" = UI07). Earlier change/validation notes are in `Docs/History`.

![LiveCut Ultra - main page](Docs/Screenshots/main.png)

| LFOs | Modulation matrix |
| --- | --- |
| ![Four tempo-syncable LFOs](Docs/Screenshots/modulation-lfos.png) | ![16-slot modulation matrix](Docs/Screenshots/modulation-matrix.png) |

- **Main:** the cutting program, randomisation ranges, the CutProc11 / WarpCut / SQPusher cut procedures, bit crusher and comb filter.
- **Modulation:** four tempo-syncable LFOs and four Wander sources, each with a live activity meter.
- **Matrix:** 16 source/destination routes (LFOs, Wanders, mod wheel, velocity, aftertouch, input envelope) with signed depth.

## Identity (v1.1.0)

| | |
| --- | --- |
| Product | **LiveCut Ultra** |
| Vendor | Xenodimensional (hosts list it under Xenodimensional) |
| Codes | manufacturer `Xeno`, plug-in `Xlcu`, bundle `com.xenodimensional.livecutultra` |
| VST3 category | `Fx|Xenodimensional` |

This is a new plug-in ID: projects saved with the old "LiveCut Enhanced" (LiveCut Community, LcCo/Lcv1)
still load that plug-in, which the installer leaves in place. Parameter IDs are unchanged, so presets/state
copied across still map.

## Using the knobs

- Drag to change, **double-click to type a value** (Enter to apply, Esc to cancel; units are optional).
- **Alt-click** or **Ctrl/Cmd-click** resets to the default.
- Modulation-matrix depth fields can be clicked and typed into directly.

## Build scripts

| Platform | Run | What it does |
| -------- | --- | ------------ |
| Windows  | `BUILD_WINDOWS.bat` (`-Clean`, `-NoInstall`, `-SkipTests`, `-JuceDir`) | VS 2026/2022 x64 Release VST3 + Standalone, runs the DSP tests, then installs |
| Windows  | `INSTALL_WINDOWS.bat` | Installs the last build (UAC): `Common Files\VST3\Xenodimensional\LiveCut Ultra\LiveCut Ultra.vst3` (XA folder icon), standalone in `Program Files\Xenodimensional Audio\LiveCut Ultra` |
| macOS    | `BUILD_MAC.command` / `BUILD_MAC_UNIVERSAL.command` | Xcode build of VST3 + AU + Standalone, DSP tests, ad-hoc signing, per-user install, auval (see `MAC_BUILD_GUIDE.txt`) |
| macOS    | `INSTALL_PLUGIN_MAC.command` | Reinstalls an existing Mac build |

JUCE: Windows uses `C:\JUCE` (8.0.15) by default; macOS finds JUCE or downloads 8.0.15 into `_deps/`.
Logs go to `Logs\` (Windows) and `MacBuild/Logs` (macOS). Editor size is remembered in
`%APPDATA%\Xenodimensional Audio\LiveCut Ultra` (macOS: `~/Library/Application Support/Xenodimensional Audio/LiveCut Ultra`).

## v1.1.0 optimisation pass

- Modulation: only modulated destinations are re-applied each block (was all 29 kernel setters every block).
- Audio thread no longer allocates per cut block (reused cut list, const-ref hand-off, fixed-size weighted
  choice, buffers pre-sized for 4 s at prepare time). Also fixes an out-of-bounds read in the weighted choice.
- Per-sample work: `exp()` only on cut fade edges (bit-identical output), bar/unit position `fmod` only when the
  integer unit position changes.
- Editor: 30 Hz timer now repaints only what changed (indicators, matrix rows, cut LED), so it idles when settled.
- Display: knobs show their intended precision/units again (the slider attachment had replaced it with
  seven-decimal text), and hosts get sensible parameter text.

-------- | --- | ------------ |
| Windows  | `BUILD_WINDOWS.bat` (`-Clean`, `-NoInstall`, `-SkipTests`, `-JuceDir`) | VS 2026/2022 x64 Release VST3 + Standalone, runs the DSP tests, then installs |
| Windows  | `INSTALL_WINDOWS.bat` | Installs the last build (UAC): `Common Files\VST3\LiveCut Enhanced.vst3`, standalone in `%LOCALAPPDATA%\Programs\LiveCut Ultra` |
| macOS    | `BUILD_MAC.command` / `BUILD_MAC_UNIVERSAL.command` | Xcode build of VST3 + AU + Standalone, DSP tests, ad-hoc signing, per-user install, auval (see `MAC_BUILD_GUIDE.txt`) |
| macOS    | `INSTALL_PLUGIN_MAC.command` | Reinstalls an existing Mac build |

JUCE: Windows uses `C:\JUCE` (8.0.15) by default; macOS finds JUCE or downloads 8.0.15 into `_deps/`.
Logs go to `Logs\` (Windows) and `MacBuild/Logs` (macOS).

---

# LiveCut Enhanced

A modern 64-bit Windows build of **Livecut**, Remy Muller's (mdsp) classic
beat-slicer from 2004, based on the BBCut algorithm (Nick Collins). This project
combines the original DSP core with a new GUI built in JUCE 8.

The GUI has a help mode: click the **?** in the top-right corner, then hover
over any control for an explanation of what the parameter does.

**Before:** Livecut only started a new rhythmic "phrase" on a bar line. Loop a region shorter than a bar, or one that didn't contain a downbeat, and the engine could get stuck, going silent (or never starting) until you stopped and restarted playback.

**The fix:** The engine now detects the playhead jump that happens at a loop's wrap point and uses that as the cue to start a fresh phrase immediately, downbeat or not.

**What it means for you:** Short loops keep cutting indefinitely, off-downbeat loops actually produce sound, and you never need to stop/restart playback to "wake" the plugin.

## Formats

- VST3 (x64, Windows)
- Standalone app (for quick testing)

## Structure

| Directory                      | Contents                                                                                                   |
| ------------------------------ | ---------------------------------------------------------------------------------------------------------- |
| `src/dsp/`                     | DSP core (BBCutter, BitCrusher, Comb, etc.), GPL code from the original, with `float_cast.h` fixed for x64 |
| `src/`                         | JUCE processor, parameters (APVTS) and editor                                                              |
| `src/ui/`                      | LookAndFeel for the modern dark theme                                                                      |
| `tests/`                       | Host-simulation regression tests for the DSP kernel (CTest)                                                |
| `vendor/JUCE`                  | JUCE 8 (cloned, not tracked in this repo)                                                                  |
| `third_party/livecut-upstream` | scheffle/Livecut (reference; the DSP source was copied from here)                                          |

## Building

Requires Visual Studio 2026 (or 2022) with the C++ workload and CMake 3.22+.

```powershell
git clone --depth 1 --branch 8.0.10 https://github.com/juce-framework/JUCE.git vendor/JUCE
cmake -S . -B build -G "Visual Studio 18 2026" -A x64
cmake --build build --config Release
```

Artifacts end up in `build/LiveCutVariant_artefacts/Release/`:

- `VST3/LiveCut Enhanced.vst3` - copy to `C:\Program Files\Common Files\VST3\`
- `Standalone/LiveCut Enhanced.exe`

## Testing

```powershell
ctest --test-dir build -C Release
```

`tests/KernelSilenceTest.cpp` drives the DSP kernel the way a host would
(arrangement loops with buffer splits at the loop wrap, block sizes aligned to
bar boundaries, loops shorter than one bar) and fails if the cutter ever stops
producing output.

## Provenance and license

- Original: [mdsp @ smartelectronix](https://github.com/mdsp/Livecut), GPL v2+
- VST3 adaptation of the DSP core: [scheffle/Livecut](https://github.com/scheffle/Livecut)
- Community hub: [mrbfrank/Livecut-64bit](https://github.com/mrbfrank/Livecut-64bit)

This project is licensed under **GPL v2 or later**, same as the original.

## Usage

LiveCut Enhanced is an effect that slices incoming audio in real time, synced to the
host transport/tempo. Three cut procedures:

- **CutProc11**: classic slicing with repeats and stutter
- **WarpCut**: accelerating/ritarding repeats
- **SQPusher**: patterns inspired by Squarepusher fills

The bitcrusher and comb filter are applied per cut. In
standalone mode (without a host transport) the plugin runs against an internal
clock at 120 BPM.
