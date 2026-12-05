# UI revision 02

Changes relative to UI revision 01:

- Parameter/knob label font: 15.0 pt -> 17.0 pt.
- Parameter label area: 22 px -> 24 px.
- Cut-procedure tabs (CutProc11 / WarpCut / SQPusher): 12.5 pt -> 14.5 pt.
- Utility buttons retain their previous 12.5 pt font.
- Replaced the first-pass raw `ui-size.txt` persistence with JUCE `PropertiesFile`.
- The remembered size is re-asserted once, 250 ms after editor creation, to survive hosts that perform a second initial view-size negotiation after the JUCE editor constructor.
- The current editor size is also retained in the `LiveCutAudioProcessor` while the plug-in instance exists, so closing and reopening the editor on the same instance restores the size immediately.
- Editor width/height are included in the host plug-in state, so saved projects can restore the instance size.
- A global preference remains as the fallback for newly-created instances.
- The global settings file is written under the user's normal JUCE application-settings location in a `LiveCutUltra` folder.
- No DSP, parameter ranges, plug-in IDs, product name, or audio behaviour were intentionally changed.
