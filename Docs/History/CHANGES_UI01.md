# UI revision 01

Changes relative to dadda123/LiveCut-Enhanced main:

- Parameter label font: 12.5 pt -> 15.0 pt.
- Parameter label area: 18 px -> 22 px.
- Panel header font: 12.0 pt -> 13.5 pt.
- Editor still resizes from 820x540 through 1680x1100.
- Editor now restores the last globally-used width and height.
- Size changes are debounced for 500 ms before writing the preference file.
- A final unsaved size is written when the editor closes.
- No DSP, parameter ranges, plugin IDs, product name, or audio behaviour were intentionally changed.
