# UI03 validation

The package intentionally does not include the JUCE source tree (`vendor/JUCE`), so a complete VST3/Standalone CMake build was not possible inside the packaging environment.

The non-JUCE DSP tests were compiled with C++17 and run successfully:

- `KernelSilenceTest`: **ALL PASS** (18 existing loop/playback regression cases)
- `SubdivSmokeTest`: **ALL SUBDIVISIONS PASS** (2, 4, 6, 8, 12, 16, 18, 24, 32 and 64 against all three cut procedures)

The modulation code uses JUCE 8.0.10 APVTS, MIDI, PropertiesFile and GUI APIs and is intended to be built with the same `vendor/JUCE` 8.0.10 tree used by the upstream project.
