THE OREGON TRAIL v0.8 — Graphical Hunting
Boot ATR or MaxFlash type 42/75 CAR on a 64 KB Atari XL/XE with BASIC disabled.

Select Graphical Game and travel between landmarks. Pause travel with RETURN.
Choose option 8 (Hunt for food) while between locations. At landmarks option 8
may instead offer the location illustration. At least one bullet is required.
Press SPACE or RETURN at the instructions screen (ESC cancels). During a hunt:
- Move with joystick in port 1; all eight directions are supported.
- Press fire in the direction of the stick, or fire in the last moved direction
  with a centered stick. SPACE also shoots. Release and press again for the
  next shot. One projectile at a time. Each fired shot costs one bullet.
- Trees and bushes block movement and shots. Three animals move in separate
  lanes: rabbit (20 lb), deer (60 lb), bison (200 lb). Animals re-enter after a hit.
- Hunt lasts nominally about 30 seconds (8 VBI frames per step NTSC, 7 PAL);
  actual duration depends on rendering overhead. ESC ends the hunt early.
- At most 100 lb can be returned from a hunt; the party uses one day of supplies.
  The result screen gives total meat shot and actual meat taken back.
- POKEY firing and hit sounds; sound is silenced when leaving the hunt.

Graphics: ANTIC mode 4 multicolour custom tiles, mode 2 normal Atari font HUD,
black background, green foliage, white and brown animals/hunter. Double-buffered
character screen; updates synchronize to the OS clock. First implementation uses
fixed terrain and three horizontal animal lanes, cell-based movement/collisions,
provisional rewards and simple animation. Further animation and balancing may be
needed after actual emulator testing.

Storage: on-demand hunting module at $8000-$8AFF, loaded from disk sectors
278-288 and 1030-1040, or matching cartridge sectors. Background $8C00-$8FFF,
font $9000-$93FF, screens $9800-$9BBF / $9C00-$9FBF, display list $A000.
Existing compressed images and palettes, PMGs, map, party and supplies assets
are byte-identical to v0.7.3. No extra RAM or VBXE. Disk has five unallocated
sectors (640 bytes raw), so next large feature likely needs a second disk side.

Build using Python 3: python make_hunt_art.py (optional, regenerates native art
already included in hunt.asm); python pack_disk.py; python pack_cart.py.
pack_disk.py automatically rebuilds the hunting overlay against current resident
symbols. Builds output into parent directory.
Tests: python hunt_test.py; python hunt_test.py --cart; python polish073_test.py;
python store_test.py; python river_test.py. These are headless CPU/OS mocks;
actual ANTIC, POKEY, joystick and PAL/NTSC timing not verified. A full journey
was not rerun to completion. Older test.test() is a legacy Enhanced-mode test
and no longer applies to the removed mode or previous hunting implementation.
