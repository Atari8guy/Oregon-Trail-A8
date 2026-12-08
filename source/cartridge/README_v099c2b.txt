THE OREGON TRAIL A8 - v0.9.9c2b
Focused player-feedback revision of v0.9.9c2a.

CHANGES
- Hunting: initial slot timers 18, 90, 162 updates, respawn delay 112-175
  updates (previously 12, 45, 78 and 16-47). In the same 20-seed,
  225-update CPU simulation used for c2a, 73 sightings versus 140 before
  (3.65 versus 7.0 per session). Same species weights, ammunition rules,
  hunt duration and graphics. Actual encounter rate depends on play and
  emulator/hardware update timing.
- Meat award: calculate free space with a 16-bit subtraction from 2000,
  then add the lesser of that space, meat shot and the 100 lb carrying cap.
  The previous routine's isolated capacity math was already intended to
  clamp; the exact reported zero-award case was not reproduced in the
  headless model. New full module test demonstrates the results screen
  showing 30 lb added at 1970 lb with 200 lb shot, inventory reaching 2000,
  and normal one-day food consumption on return (1985 with five people on
  filling rations). 72 targeted capacity cases per cartridge boot bank.
- River depth: c2a never sampled RANDOM for depth; Kansas and Big Blue
  had a base of one foot plus floor(rainpack/2). Add a 0-3-foot POKEY
  RANDOM ($D20A) term on a new river/day, stable when viewing options again
  that day; accumulated rain still adds depth. This is a gameplay
  approximation, not an exact reproduction of Apple II river hydrology.
  CPU tests inject all four RNG outcomes for each river, 64 dates each,
  verify caching and the rain contribution. POKEY hardware randomness
  itself is not certified by the mocked CPU test.
- Victory-to-summary: keep DMA disabled during bitmap cleanup, OS editor
  restoration, summary generation and flash score writing; wait for an
  OS VBI clock change before restoring DMA. This also avoids exposing a
  mapped cartridge bank during the summary transition. Real ANTIC rendering
  still requires Altirra or hardware confirmation.
- Arrival date repeated in the journey summary (the victory artwork already
  displayed the actual date), including year rollover.

TESTS
python pack_cart.py
python test099c2b.py
python test099c2b_previous.py
python test099c2a_visual.py
python test099c2.py
python test_combined.py
python test_history.py
All listed test areas passed in the CPU model for both boot banks. The
previous c2a regression harness was rerun with the intentional new hunting
pacing expectation. Both cartridge types contain identical ROM payloads.
Original c2a historical harness and logs retained. Full emulator graphics,
real POKEY randomness, physical flash and full graphical journey still need
playtesting. Mainframe payload and history page data, victory artwork, and other
existing graphic assets unchanged. The history viewer is relinked to new
resident addresses; its regression tests pass. Both new images have blank flash journals.
Back up saved scores before replacing an existing image. No public disk build.
