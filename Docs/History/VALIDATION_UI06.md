# UI06 validation notes

## Performed

- Existing DSP regression executable compiled and ran against the packaged DSP sources: **18/18 regression cases passed** (`ALL PASS`).
- Subdivision smoke test compiled and ran across all ten SubDiv values and all three cut procedures: **30/30 combinations passed** (`ALL SUBDIVISIONS PASS`).
- Static diff review checked:
  - MAIN / MODULATION are laid out before the pattern-selector group;
  - Retrig OFF -> ON edge is detected independently for each LFO and Wander source;
  - transport/loop/playhead retrigger plumbing from UI05 is retained;
  - MIDI notes still do not retrigger LFOs;
  - negative modulation is painted after the base rotary arc rather than underneath it;
  - orange, purple and teal control families use distinct complementary negative colours;
  - matrix negative-depth colour follows the same contrast helper;
  - saved-state version marker is advanced to 6 without changing parameter indices.

## Build limitation

The archive intentionally does not contain `vendor/JUCE`, so an end-to-end VST3/Standalone JUCE build is not performed in this packaging environment. Use the same JUCE 8.0.10 `vendor/JUCE` checkout that successfully built UI05.
