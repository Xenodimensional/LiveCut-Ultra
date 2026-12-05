# UI05 validation notes

## Performed

- Existing DSP regression executable compiled and ran against the packaged DSP
  sources: **18/18 regression cases passed** (`ALL PASS`).
- Subdivision smoke test compiled and ran across all ten SubDiv values and all
  three cut procedures: **30/30 combinations passed** (`ALL SUBDIVISIONS PASS`).
- Static review checked:
  - MIDI notes no longer participate in LFO retrigger events;
  - transport-start/timeline-jump retrigger plumbing;
  - host-PPQ anchoring for tempo-synchronised Retrig LFOs;
  - Fade In = 0 bypasses fade attenuation;
  - Sync-dependent Rate/Division enable-state UI;
  - larger bipolar source meters;
  - separate negative-modulation colour for meters, knob rings and matrix depth;
  - matrix Source selection auto-enables/disables the route.

## Build limitation

The archive intentionally does not contain `vendor/JUCE`, so an end-to-end
VST3/Standalone JUCE build is not performed in this packaging environment.
Use the same JUCE 8.0.10 `vendor/JUCE` checkout that successfully built UI04.
