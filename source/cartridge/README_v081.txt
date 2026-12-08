THE OREGON TRAIL v0.8.1 — Hunting artwork, fort prices and river loss report

Boot the ATR or either 1 MB MaxFlash CAR on a 64 KB Atari XL/XE, BASIC off.

- The store summary now shows selected quantity @ unit price / extended cost.
  The parts line shows the shared unit price for wheels, axles and tongues.
  Prices use the existing fort markup and exact monetary calculations.
- Hunter: eight white directional silhouettes converted from the user's
  reference sheet into the existing 2x2 ANTIC mode 4 tile footprint. Deer and
  bison use the supplied white silhouettes in both directions. The downed
  bison remains for eight hunting updates, roughly one second, then respawns.
  Dead bison do not register extra hits. Rabbit, terrain, shooting, ammo,
  rewards, carry limit and hunt duration are otherwise unchanged. Sprites use
  a single pose per direction rather than a separate walking cycle.
- Failed river crossing: retains the accident pose for 48 VBI ticks, then
  clears the interior of the framed river and displays a high-resolution
  white-bordered loss report. Report lists the actual food loss (0–40 lb),
  any ox lost and a party-health warning. No new penalties for ammunition
  or wagon parts; existing simulation rules unchanged. SPACE/RETURN dismiss.
  Successful crossing behavior unchanged.
- Existing compressed landmark art, map, store illustrations and all other
  assets are untouched. Still fits a single enhanced-density disk.

Build: python pack_disk.py; python pack_cart.py. Optional: python
update_hunt_art.py regenerates the new tiles from the three included PNG
references using Pillow and NumPy. Do not run the legacy make_hunt_art.py
unless intentionally restoring the previous placeholder art.

Tests: python store_test.py; python hunt_test.py; python hunt_test.py --cart;
python river_test.py; python refinement081_test.py. CPU/OS mocks only,
not a full Atari video or sound emulator. Real ANTIC rendering, joystick
feel, colours and timing still require testing. Full journey not retested.
