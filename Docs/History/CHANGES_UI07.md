# UI07 changes

## Retrigger engine

- Reworked modulation retrigger handling around explicit per-source retrigger requests.
- The processor now listens for each LFO/Wander Retrig parameter changing from OFF to ON and publishes an atomic reset request to the audio thread. This makes a manual mid-pattern enable deterministic instead of relying only on block-by-block boolean polling.
- Transport retrigger detection now uses multiple host signals when available:
  - transport start;
  - discontinuities in host sample position;
  - backwards or unexpected PPQ jumps;
  - explicit DAW loop points / loop wrap detection.
- Transport events only retrigger LFO/Wander sources whose Retrig latch is enabled.
- MIDI note-on events remain deliberately excluded from retrigger behaviour.
- State version advanced to 7; no parameter order or plug-in identity changes.

## Help mode / tooltips

- Removed always-on tooltips from modulation source controls, page tabs, matrix rows and the About close button.
- Tooltips are now enabled only while the `?` Help mode is active.
- Added Help-mode descriptions for every LFO control: Wave, Rate, Sync, Division, Phase, Uni, Retrig and Fade In.
- Added Help-mode descriptions for every Wander control: Rate, Sync, Period, Feel, Smooth, Range, Uni and Retrig.
- Added Help-mode descriptions for matrix slot enable, source, destination and signed depth controls.
