THE OREGON TRAIL A8 - v0.9.9c2a player-feedback fixes
Baseline v0.9.9c2. Both 1 MiB MaxFlash cartridge formats supported.

PLAYER-REPORTED FIXES
- Normalize the real Atari CIO RETURN/EOL byte $9B to the program's $0D
  convention before masking. ESC ($1B) remains distinct. SPACE resumes
  the journey; RETURN pauses at the current event, without travelling another day.
- Trade prompts explicitly label the two directions: Give / Get, followed
  by Y/N. Prices, commodity quantities and transaction validation unchanged.
- Prevent duplicate death messages: once the disease-specific travel modal
  reports a death, clear that person's pending death notice. Deferred disease
  deaths now say illness rather than always exhaustion. Survivor state is
  still maintained independently from the notification queue.
- Keep DMA blanked during supply-page setup, rafting module and font load,
  and scene-to-editor transitions; clear stale screen contents before restoring
  the editor. Visual confirmation with ANTIC/Altirra still required.
- Hunt actor slots respawn after walking off the screen or being shot. The
  three-slot engine is retained; new encounters are weighted toward rabbits
  (5/8 spawn roll), deer (2/8) and occasional big game (1/8). A second kill
  while a corpse is visible cannot resurrect the previous corpse. Time limit,
  ammunition usage, 100-pound carrying cap and 2000-pound wagon cap unchanged.
- Victory picture: assign purple and green consistent hardware color indices
  across the relevant 8-scanline palette boundaries to eliminate the unwanted
  horizontal blue seam. Composition and illustration are unchanged.
- Oregon Top Ten screen: 10 descending scores, Name / Points / Rating,
  Trail guide (>=6000), Adventurer (3000-5999), Greenhorn (<3000), scoring help.
  Empty entries are dashes; names retain the existing eight-character limit.
  Independence Rock still engraves the leading three names. No sample scores
  from the screenshot have been inserted as actual player records.
- Expanded append-only flash journal: 128-byte records, 110-byte score table,
  sum/XOR checksums and final commit byte. Legacy 64-byte three-entry records
  can be loaded from a retained journal. Existing reserved banks $20-$27 only;
  no erase commands. Capacity 512 new slots in an empty journal, fewer if legacy
  records are present. New CAR images have blank journals; back up the existing
  cartridge image/flash contents before replacing it. Do not assume installing
  a new image transfers your saved scores. Legacy scores are readable if the
  original reserved journal is retained in a correctly prepared new image.
- Expanded score table survives switching to Mainframe and back. The resident
  extension uses otherwise unused missile RAM (missile graphics disabled) and
  moved cartridge sectors; score screen is an on-demand overlay. Mainframe
  and history content unchanged. No public disk release in this build.

TESTS
python pack_cart.py
python test099c2a.py
python test099c2a_visual.py
python test099c2.py
python test_combined.py
python test_history.py
Targeted tests use actual cartridge CPU instructions, not a real video renderer.
Both boot banks: real CIO return, ESC distinction, no double death report,
legacy score migration, sorted ten entries, cold boot, interrupted and read-only
flash writes, ratings/help, 20 simulated 225-update hunting sessions per bank
(140 sightings per 20 hunts, including 80 rabbits, 49 deer, 11 big game).
Supply and raft option transitions, victory and summary, core v099c2 gameplay,
mainframe mode switching and history checks passed. Real-hardware flash and
visual confirmation of timing/palette fixes remain outstanding. Older tests
that assume three scores or previous event frequency are historical harnesses.

NEXT: v0.9.9d combined remaining fidelity/presentation features after confirmation.
