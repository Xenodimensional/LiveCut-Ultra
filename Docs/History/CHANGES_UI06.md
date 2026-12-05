# UI06 changes

- Moved the MAIN / MODULATION navigation group to the left of the CutProc11 / WarpCut / SQPusher selector.
- Made Retrig immediately observable: switching a source's Retrig control from OFF to ON now resets that LFO/Wander source at once.
- Retrig remains transport-aware while enabled: transport start, DAW loop wrap and playhead/timeline jumps reset the source; normal MIDI notes do not.
- Improved negative modulation visibility on rotary knobs by drawing the modulation overlay after the base value arc and on a separate inner ring.
- Added complementary negative-modulation colours by control family:
  - orange controls -> sky blue;
  - purple LFO/procedure controls -> yellow/gold;
  - teal FX/Wander controls -> pink.
- Applied the same complementary polarity colours to LFO/Wander activity meters and negative modulation-matrix depth.
- Added Retrig tooltips describing its transport behaviour.
- Bumped the saved state marker to UI06/state version 6 (no parameter index migration is required for this revision).
