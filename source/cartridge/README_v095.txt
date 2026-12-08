THE OREGON TRAIL A8 v0.9.5 (1 MiB MaxFlash CAR, 64 KB XL/XE)

Endings: daily deaths due to starvation, cold or exhaustion now queue a named
cause-of-death message on the established colour travel scene. Disease deaths
retain the existing named cause display, and river/rafting drowning reports
retain their existing presentation. Daily causes prioritize starvation, then
cold, then exhaustion when several conditions contribute. A lost party is
shown a native black-and-white tombstone engraved with the leader's name.

Scoring: survivor health 75+ = 500, 50-74 = 400, 25-49 = 300, 1-24 = 200,
0 = 0. Four points per ox, two per clothing set and each wagon spare,
one per 25 lb food, one per 50 bullets, one per $5 remaining cash. Each
category rounds down independently. Multiply total by 1/2/3 for banker,
carpenter/farmer. The formula is provisional for play balancing.

High scores: top three successful journeys in descending score order;
initial engraved names B FORD, E KIM, H JORDAN with zero points. Ties retain
older entries first. Press H at the occupation screen or proceed from the
ending summary. Table stays in resident RAM between games, but is reset
by a cold boot. No flash writes or disk-save support in this release.
When the table changes, the names are drawn into the Independence Rock
foreground stone when that illustration loads. Letter glyphs support A-Z;
other name characters display as spaces on the engraved art.

Memory: on-demand ending and engraving overlays in $8900-$8DFF and
$8E00-$8FFF; loaded only at safe menu/travel/landmark boundaries. Tombstone
bitmap loaded from sectors 1120-1137 into $9000. Ending sectors 1138-1147;
engraving sectors 1148-1151. Existing artwork, hunting and rafting source
assets unchanged. All previous labelled text strings preserved.

Build: python pack_cart.py. Cartridge files are written to parent directory.
Internal ATR staging file is NOT a playable disk release. Tests: python
test095.py; python integrated092_test.py; python test093.py (older regression
fixtures may assume earlier scoring/graphics). CPU-level tests mock OS,
ANTIC and sound. Actual colour/timing and full journey need emulator testing.
