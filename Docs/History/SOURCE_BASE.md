# Source base

This package was prepared from the public `dadda123/LiveCut-Enhanced` main branch as inspected on 2026-08-10, then carried forward through the user's LiveCut Ultra UI01/UI02 revisions.

Base commit seen during preparation:

    f8f33a4fdb71ae44b0ef01579b0a7e56013d8da1

The upstream project uses JUCE 8.0.10 from `vendor/JUCE` and is licensed GPL v2 or later.

Files intentionally changed through UI / modulation revision 03:

- `CMakeLists.txt`
- `src/Params.h`
- `src/PluginEditor.cpp`
- `src/PluginEditor.h`
- `src/PluginProcessor.cpp`
- `src/PluginProcessor.h`
- `src/ui/LiveCutLookAndFeel.h`
- `src/ui/AboutOverlay.h` (earlier comment-only change reflecting label sizing)
- `tests/SubdivSmokeTest.cpp` (new)

Documentation added by this package:

- `BUILD_WINDOWS.md`
- `CHANGES_UI01.md`
- `CHANGES_UI02.md`
- `CHANGES_UI03.md`
- `SOURCE_BASE.md`

The original LiveCut DSP source files remain unchanged. The plug-in product name, bundle ID and manufacturer/plugin codes also remain unchanged. UI03 adds APVTS parameter IDs for the new modulation system and enables MIDI input for Mod Wheel, Velocity and Aftertouch sources.
