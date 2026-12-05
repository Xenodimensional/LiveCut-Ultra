# LiveCut Enhanced - UI04 changes

This pass builds on UI03 without changing the plug-in product name, bundle ID,
manufacturer code, or plug-in code.

## Header/navigation

- Moved the **MAIN** page button so the header order is now:
  **CutProc selector -> gap -> MAIN -> MODULATION**.
- Kept a larger visual gap between the CutProc selector and the MAIN/MODULATION
  page group than between MAIN and MODULATION, so the two concepts remain
  visually distinct.

## Modulation timing

- LFO tempo-sync choices now include straight and triplet values:
  1/1, 1/1T, 1/2, 1/2T, 1/4, 1/4T, 1/8, 1/8T, 1/16, 1/16T,
  1/32, 1/32T, 1/64, 1/64T.
- Wander tempo-sync choices now begin with note divisions down to 1/64,
  including triplets, followed by the existing long periods:
  1 bar, 2 bars, 4 bars, 8 bars, 16 bars, 32 bars, 64 bars.
- Existing UI03 LFO/Wander saved division indices are migrated to the new lists.

## Matrix

- Added **Seed** as a modulation destination, directly after SubDiv.
- Existing UI03 matrix destination indices are migrated so old routes continue
  to point to their original destinations.
- Matrix rows now shrink dynamically (down to 30 px) so all 16 slots can fit in
  the available viewport on a maximised 1080p editor where possible, instead of
  requiring scrolling after approximately slot 14.
- Active matrix amount/depth sliders receive a soft glow around the bipolar
  modulation amount and thumb.

## Modulation visual feedback

- Main-page knobs that are valid modulation destinations now display a coloured
  modulation halo/arc from their base value toward the current modulated value,
  plus a bright marker at the modulated position.
- LFO and Wander panels use a tighter cell layout.
- Each LFO/Wander panel has a small square animated source indicator in its
  header, driven by the current source value.

## State format

- Modulation/UI state version is now 4.
- UI01/UI02/UI03 state migration is retained.

## Provenance

- The existing LiveCut Enhanced name and plug-in identifiers remain unchanged.
- Changed source files carry a dated 2026-08-10 modification notice while preserving the
  original GPL and copyright notices.
