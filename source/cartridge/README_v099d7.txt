THE OREGON TRAIL A8 - v0.9.9d7
Integrated approved Fort Walla Walla and Willamette Valley artwork.
Baseline: v0.9.9d2 cartridge, with final d7 viewer assets copied exactly.
Native 160x160 bitmaps and palette tables are packed without requantization.
Four single-scanline PMG players per scene; masks in cartridge sectors 1800
(valley) and 1801 (Walla). Existing PMG loader restores original player
colors/priority and disables player DMA on exit. Map and detour unchanged.
Game uses actual arrival date; viewer uses illustrative fixed dates.
No intended gameplay changes. Hunting and rafting source unchanged; modules
rebuilt for relocated resident labels. Mainframe, dialogue and history data
unchanged. Flash journal location and formats unchanged; distributed images
have blank journals. Back up prior saved scores and graves before replacing.
Build: python build.py; python pack_cart.py (outputs in parent directory).
pack_approved_art.py is the authoritative landmark packer; do not run the
older art converters to regenerate approved bitmaps.
Tests: test099d7_art.py, test099c2a_visual.py, test_history.py, test099d.py
(--old / --new). Both boot banks passed targeted artwork, PMG, map, victory,
summary, routes, dialogue, flash persistence and history tests. Combined
route test timed out after standard-bank pass; new-bank run passed separately.
CPU mocks do not render ANTIC/GTIA scanlines. Altirra/real hardware visual
confirmation of integrated cartridge and full playthrough remain outstanding.
