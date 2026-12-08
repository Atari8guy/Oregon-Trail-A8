THE OREGON TRAIL v0.8.1.2 — River banks, transparent wagon, The Dalles

Build: python pack_disk.py; python pack_cart.py (outputs in parent directory).
64 KB Atari XL/XE, BASIC disabled, enhanced-density ATR or MaxFlash CAR.

River crossings: the original wagon tile data remains intact in a scratch font.
Every occupied sprite tile is composited into the active character set, with
its blue (01) pixels transparent to the underlying river or bank. Banks use
PF3 brown ($36), with the existing diagonal shapes and white frame preserved.
All crossing timings, outcome rules and loss reports remain unchanged. The
assembler now supports explicit checked short branches (.S) for local loops.

The Dalles: pink/red highlights ($4A) and dark red shadows ($44), including the
foreground rocks. The lower river uses one blue plus white foam to make room
for the rock colour. Other asset and overlay files remain byte-identical.
The bitmap is already prepared and packed; recolor_dalles.py documents the
conversion from v0.8.1.1 asset15.bin, not a required build step.

Tests: python river_test.py (every sprite tile compared to a pixel-level
reference compositor on all crossing paths); python refinement081_test.py
(disk and two cartridge variants, loss reports and fort prices);
python dalles0812_test.py (actual on-demand decompression of The Dalles and
adjacent locations on disk and both cartridge variants).
All passed in CPU/OS mocks. Actual ANTIC timing, colors, and animation
smoothness need checking in Altirra or on hardware. Full journey not retested.
