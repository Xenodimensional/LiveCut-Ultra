# UI04 validation notes

## Performed in this package

- Static source assertions checked:
  - new LFO straight/triplet sync list;
  - Wander note/triplet divisions followed by 1/2/4/8/16/32/64-bar periods;
  - Seed modulation destination;
  - state version 4 and migration logic;
  - knob modulation display plumbing;
  - matrix active-route glow plumbing.
- Existing DSP regression executable compiled and ran against the DSP sources:
  **18/18 regression cases passed** (`ALL PASS`).
- Subdivision smoke test compiled and ran against all ten main SubDiv values and
  all three cut procedures: **30/30 combinations passed** (`ALL SUBDIVISIONS PASS`).
- The JUCE 8.0.10 `LookAndFeel_V4::drawLinearSlider` override signature and
  `juce::var` conversion APIs used by the new drawing code were checked against
  JUCE 8.0.10 headers.

## Not performed here

The distributable source intentionally does not include `vendor/JUCE`, and the
build environment used to package this archive has no network access. Therefore
an end-to-end VST3/Standalone JUCE build was not possible here. Build UI04 in the
same local environment used successfully for UI03, with JUCE 8.0.10 at
`vendor/JUCE`.
