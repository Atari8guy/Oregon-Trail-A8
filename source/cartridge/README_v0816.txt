v0.8.1.6 — Hunting detail, food report and real-time limit

Hunting retains the 16x32 logical-pixel sprite footprint introduced in v0.8.1.5. The hunter poses and deer/bison/carcass artwork are resampled directly from the supplied references at the larger size, with redesigned rabbit, bear and terrain silhouettes. Monochrome glyphs now store eight independent rows per 4x8 tile rather than doubled scanlines. A constrained shared glyph atlas approximates rare patterns to fit the standard Atari's 128-character limit; HUD glyphs are protected. Terrain uses paired multicolour rows. The supplied PNG preview is rendered from that atlas, not an Altirra screenshot.

Hunts end automatically after 30 nominal seconds of OS VBI time (1500 PAL or 1800 NTSC ticks, checked between frames), even when rendering takes longer. ESC still permits ending early. The results always report meat shot and food added, including zero and amounts below 100 lb. A separate warning appears when the 100 lb cap applies. Animal sighting schedules, regional fauna, ammo usage, rewards, and the one-day cost are unchanged.

Build from this directory: python pack_disk.py; python pack_cart.py.
Optional art regeneration (Pillow, NumPy): python refine_hunt_art.py, then rebuild.
Tests: python hunt_test.py; python hunt_test.py --cart; python fidelity0816_test.py. These are CPU/graphics-data tests, not video or real-time hardware emulation. PAL and NTSC deadline tests use a simulated VBI clock; actual timing, rendering, and joystick feel should be checked in Altirra. The old scale0815_test.py and scale_hunt.py describe the previous exact-doubling implementation and are retained for reference, not current acceptance tests.
All 58 existing non-hunting art files are byte-identical; sector comparison confirms only the 25 hunting overlay sectors changed. The disk remains enhanced density, and the 64 KB RAM requirement remains unchanged.
