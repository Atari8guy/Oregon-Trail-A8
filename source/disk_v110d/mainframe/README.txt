THE OREGON TRAIL A8 - 1978 MAINFRAME EDITION v0.9.9.1c
Standalone XEX test, December 2026

Source reference: OREGON version 01/01/78, Creative Computing May/June
1978, pp. 137-139, checked against the supplied scan and the public
transcription https://github.com/clintmoyer/oregon-trail/blob/master/original/oregon.bas.
The ASCII title is an Atari adaptation of the user's reference.

Test in Altirra: Atari XL/XE, 64K, BASIC disabled. Press RETURN at the title. Enter numbers and words followed by RETURN.
ESC exits to Atari OS in this standalone version. Cartridge integration
will restore the cartridge menu exit. No changes to d29 or the Graphical
Edition have been made.

CHANGES SINCE 0.9.9.1b2
- Implement BASIC lines 6140-6280 using coherent 24-bit RTCLOK snapshots.
  Measure from the completed prompt to receipt of RETURN, excluding the
  following newline/scroll. Handle 24-bit counter rollover and carry races.
- NTSC uses nominal 60 Hz, PAL 50 Hz. Represent adjusted time in 1/300 s
  units (5 per NTSC tick, 6 per PAL tick); subtract skill-1 seconds, clamp
  at zero. Incorrect responses yield exactly 9 seconds, as in BASIC.
  Keep the prior safety cap of 14 seconds of raw response time. Actual
  hardware/OS keyboard latency and nominal frame-rate tolerances remain.
- Compare exact adjusted time at the one-, two- and four-second thresholds;
  preserve fractional hunting, rider, bandit and wild-animal costs in
  fifteenths of an inventory unit. Hunting probability uses a 1/15-percent
  threshold approximation. These are fixed-point approximations, not CDC
  floating point. Case-insensitive Atari input and backspace remain supported.
- Title and all three instruction-page bitmaps and all 64 glyphs matched
  the b2 build byte-for-byte. Standalone load origin moved to $1800 for space.
- Tests: 520 combinations of clock, word, region and skill, 60 wrong-word
  tests, editing/Return/rollover/coherency/scroll timing, 70 shooting-driven
  consequence checks, 3 probability-boundary cases; all prior arithmetic,
  gameplay, scrolling and page tests pass. Only modeled CPU/OS testing;
  Altirra and actual hardware timing verification remain pending.

CHANGES SINCE 0.9.9.1b
- Instructions are shown on three static pages, with RETURN to advance.
- Title prompt reads PRESS RETURN TO BEGIN; other keys are ignored (except ESC).
- Gameplay and font are unchanged. Paging CPU tests pass.

CHANGES SINCE 0.9.9.1a
- Retain the exact approved title bitmap, amber colors and font glyphs.
- Restore the original extended instructions and much of the event,
  hunting, medical, victory and funeral narrative. Keep Atari-specific
  prompts, replay, current terminology for Indigenous people, and the
  adapted calendar. This is not a verbatim transcript of all prompts.
- Store fractions in fifteenths alongside whole inventory and mileage.
  Fort supplies preserve exact thirds; fort bullets are floored as in
  BASIC line 2440. Ox-team travel preserves exact fifths. Random mileage
  and inventory gains/losses use a uniform fifteenth-unit approximation.
  Whole displayed inventory is retained and fractions are discarded at
  the next turn, after checking victory, matching BASIC 1850-1900.
- Approximate rider and mountain curves at nearest 10-mile increments
  with half-percent probability resolution, versus 100-mile bands.
- Correct the rejection boundary in randbelow; no extra weight for zero.
- Restore the strict 950-mile mountain threshold and clothing checks
  including fractional values. Re-prompt rather than restart a turn
  when hunting without sufficient ammunition.
- Permit the December 20 turn, and compute the final travel fraction,
  arrival day and unused food refund before truncating. Calendar uses
  real dates (including a possible January 1848 arrival), not the
  erroneous date arithmetic of the original listing.

LIMITATIONS / NEXT MILESTONE
The original CDC BASIC used floating point and fractional shooting time.
This adaptation still approximates stochastic values and probability
curves, accepts integer purchases, and caps negative stocks/losses.
Shooting time is fractional but uses nominal 50/60 Hz and a 14-second cap. In particular, clamping negative food before a
final-turn refund can differ from the original. Real keyboard response, PAL/NTSC hardware verification and cartridge
integration remain for subsequent milestones.

MEMORY / BUILD
Code begins $1800. Display lists at $7E00/$7F00; circular bitmap RAM
$8000-$A13F. BASIC must be disabled. The enlarged standalone layout
requires a dedicated integration review before it is placed in a cart.
Build from this directory with Python 3:
  python generate.py
  python font.py
  cat game.inc runtime.asm font.inc > texttrail.asm
  python build.py

TESTS (all passed on the included build)
  python test.py
  python fidelity_test.py
  python journey_test.py
  python video_test.py
  python precision_test.py
CPU-level modeled OS keyboard, random input and display-list behavior;
not a cycle-accurate Atari emulator or physical hardware test. 19 prior
rule checks; 288 final-turn fraction/refund cases; 17 dates; seven fort
cases; 12 mileage cases; 11 RNG ranges (all accepted bytes); fractional
repair and mountain threshold; winning journey; death and replay;
75 scroll transitions; no-ammunition reprompt and winter boundary.
Approved title bitmap and 64 font glyphs SHA-256 identical to 1a.

  python paging_test.py
  python shooting_test.py
  python presentation_hash.py
