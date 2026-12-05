# UI07 validation notes

## Performed

- Existing DSP regression executable compiled and ran against the packaged DSP sources: **18/18 regression cases passed** (`ALL PASS`).
- Subdivision smoke test compiled and ran across all ten SubDiv values and all three cut procedures: **30/30 combinations passed** (`ALL SUBDIVISIONS PASS`).
- Static review checked:
  - APVTS listener registration/removal is balanced for all four LFO and four Wander Retrig parameters;
  - OFF -> ON Retrig changes publish a per-source atomic retrigger request;
  - audio-thread transport retriggers are built from sample-position discontinuity, PPQ discontinuity/backwards movement, explicit loop points, and transport start;
  - only sources with Retrig enabled receive automatic transport reset bits;
  - MIDI note events do not retrigger modulators;
  - all direct `setTooltip` calls in the main editor and About overlay are Help-mode gated;
  - LFO/Wander controls are added to the existing dynamic help system.

## Build limitation

The archive intentionally does not contain `vendor/JUCE`, so an end-to-end VST3/Standalone JUCE build is not performed in this packaging environment. Use the same JUCE 8.0.10 `vendor/JUCE` checkout that successfully built UI06.
