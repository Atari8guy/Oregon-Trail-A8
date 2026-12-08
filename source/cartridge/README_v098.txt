THE OREGON TRAIL v0.9.8 - Combined cartridge

1: 1985 Graphical Edition (v0.9.7 engine)
2: 1978 Mainframe Edition (approved v0.2 text game)
3: A History of the Video Game (21 pages)

The text edition uses the same amber 64x24 terminal and gameplay as the
standalone v0.2. ESC at any text input prompt returns to the main menu.
Answering NO to PLAY AGAIN also returns; YES restarts the text edition.
Leaving a journey discards its current progress. The graphical high-score
record and disk status are preserved in RAM across mode changes. The
optional D2 save disk from v0.9.6 is unchanged. The text edition does not
use the graphical scoring system.

The mainframe engine loads into $2000-$65F5 from cartridge sectors
1284-1423; its bitmap occupies $7000-$913F. The resident $0700 loader
reloads the graphical engine when exiting the text game. The session
score backup is at $0A80-$0AA3. Both MaxFlash 1 MiB types are supported.
64 KB RAM, BASIC disabled. No VBXE required. Cartridge-only release.

Build: python pack_cart.py (Python 3; uses the retained asset builders).
The mainframe subdirectory contains integrated source and its generator.
The XEX-shaped intermediate built in that folder is a cartridge payload,
not a standalone executable: it assumes the resident cartridge loader
and an open keyboard channel. Use the earlier standalone v0.2 for XEX.
The old standalone tests in that directory are reference fixtures; use
python test_combined.py for the integrated engine. Also run
python test_history.py and python test096.py (the latter needs the optional
Oregon_Trail_High_Scores.atr in the parent directory).

Tests: real assembled ROM bytes, mocked CPU/OS/ANTIC address logic.
Both power-on bank variants: option 2, scrolling, input, purchases,
travel, death, replay, ESC and NO exit, session-score preservation,
history and graphical selection. A complete successful mainframe journey
passed on the new cartridge model. All 21 history pages, D2 score disk
regression and engraving tests passed on both bank variants.
Actual video timing and full graphical playthrough not retested.
The 1978 adaptation still has the previously documented approximations
relative to the printed 1978 BASIC listing; no fidelity changes here.
