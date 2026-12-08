THE OREGON TRAIL A8 — v0.9.9c2 combined gameplay fidelity test build
Baseline: v0.9.9a1. Includes work on all five intervening milestones.
Reference: Giacomo Paganelli, The Oregon Trail on the Apple II (1985),
sections 4–9 and 11, https://github.com/payrings/theoregontrail
This is a gameplay approximation, not seed-for-seed Apple II equivalence.

CHANGES
- Cumulative hardship (0–139), integer 90% retention with upward rounding
  of the recovery amount, party health bands, ration, pace, precipitation,
  temperature, clothing, illness and accumulated exposure penalties.
- Separate 10-day illness and 30-day leg-injury counters. A repeat illness
  before recovery kills; leader protected from illness while others live.
  Supply panel displays remaining recovery days instead of legacy HP.
  Scoring uses party health band for each survivor.
- Select 1–9 rest days; waiting, trade, hunting and delays use stopped-day
  pace. Food is still consumed. Calendar rolls over to the next year,
  including December travel instead of a fixed winter game-over.
- Five regional climate zones, monthly temperature and rain thresholds,
  accumulated precipitation, snow and illness travel penalties.
- Event selection on travelling days that do not end at a landmark; illness
  chance depends on hardship, fruit is seasonal, injuries and breakdowns
  occur, and breakdowns without spares block onward travel until repaired.
- River depth responds to accumulated rain; ferry only Kansas/Green, $5,
  2–6 day wait, swift-current risks. Snake River guide costs two clothing
  sets; guided risk reduced by about 80%. Big Blue has no ferry.
- Trade attempts cost one day. Fourteen pre-set barter offers cover all
  seven goods, with two no-offer outcomes; inventory checks are atomic.
- Hunting 100 lb carry limit and 2,000 lb wagon cap, correct displayed
  amount added, rabbit/deer selection changes in western region. Existing
  graphical hunting assets and four-species presentation retained.
- Obsolete alternative graphical engine text-menu/store branches removed
  to reclaim resident RAM; independent Mainframe Edition unchanged.

LIMITATIONS / STILL TO VERIFY
Exact original probability tables, several individual events, simultaneous
same-day events, exact weather persistence and decimal rain/snow/temperature
arithmetic remain approximated. Four visible weather conditions retained.
Illness identity/recovery timer is simplified; forced illness and exposure
are approximate, as are snow/illness speed effects. River depth is whole feet,
losses remain the earlier simplified mechanism, bottom/current and guide
rules approximate, guide fee fixed at two sets; no dynamic width/current
report. Trading uses fixed offers rather than continuously varied prices;
fort single-ox purchase and original full hunting species/spawn table not
implemented. No full graphical journey / original statistical parity test.
Fort Walla Walla, Barlow toll, complete dialogues, tombstone persistence,
audio and final compatibility remain subsequent milestones.

TESTS (CPU model; not full emulator or physical Atari)
python pack_cart.py; python test099c2.py; python test_combined.py;
python test_flash0985.py; python test_history.py.
All passed on final build. The 504 speed cases cover both boot banks;
other targeted tests cover health, weather, year rollover, barter, rest,
guide, hunting limits and scoring. Legacy tests tied to the previous rules
are retained for historical reference and are not all expected to pass.
Intro legacy harness still expects an obsolete enhanced-mode placeholder.
Real hardware, PAL/NTSC rendering, complete graphical journeys pending.

Both CAR files have blank flash journals. Back up existing high scores.
Use the correct type for your hardware: 42 original, 75 new MaxFlash.
No public disk distribution yet; generated ATR is staging data only.
