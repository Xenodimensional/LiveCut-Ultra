# LiveCut Enhanced - UI05 changes

This pass builds on UI04 without changing the plug-in product name, bundle ID,
manufacturer code, or plug-in code.

## LFO/retrigger fix

- Removed the old behaviour where a Retrig-enabled LFO/Wander was reset by every
  incoming MIDI note.
- Retrig now responds to transport start and host timeline jumps/arrangement-loop
  wraps.
- Tempo-synchronised LFOs with Retrig enabled are anchored directly to host PPQ
  position between retriggers, preventing accumulated timing drift.
- The host anchor is renewed at transport start and loop/playhead jumps.
- Free-running LFOs still use the Rate control and reset at transport/loop events
  when Retrig is enabled.
- Fade In = 0 explicitly means full modulation immediately; it is not required for
  the LFO to advance.
- Rate is dimmed while Sync is active, and Division is dimmed while Sync is off,
  making it clear which timing control is actually in use.

## Modulation source indicators

- Replaced the tiny header indicator with a dedicated large bipolar source meter at
  the right side of every LFO/Wander panel.
- The meter has a visible zero centre line.
- Positive output uses the source accent colour.
- Negative output uses a contrasting magenta colour.
- The marker and travelled amount both glow, making slow movement much easier to
  see at 1080p.

## Main-control modulation feedback

- Positive modulation keeps the destination's normal accent colour.
- Negative modulation now uses the same contrasting magenta colour.
- The modulated-position marker and glow are larger/brighter than UI04.

## Matrix

- Negative depth amounts use the contrasting magenta colour and glow.
- Choosing any source other than Off automatically enables that matrix row.
- Returning the Source selector to Off automatically disables the row.
- Destination/depth/enable changes refresh the route glow immediately.

## State format

- State version is now 5.
- No parameter indices changed in UI05, so no new migration is required.
- UI01/UI02/UI03/UI04 migration remains intact.
