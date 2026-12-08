THE OREGON TRAIL A8 - v0.9.9d
Graphical Edition feature completion candidate; 1 MiB MaxFlash cartridge.
Baseline: player-approved v0.9.9c2b.

NEW FEATURES
- Blue Mountains fork: direct to The Dalles (125 mi) or Fort Walla Walla
  (55 mi) and onward to The Dalles (120 mi). The detour adds 50 miles.
  The fort has a supply store at 2.5x Matt's prices, three conversations,
  a newly drawn schematic native bitmap, and a trail map detour/marker.
  The new fort is place ID 17, preserving the old IDs and final valley ID 16.
- Barlow Toll Road: selectable from The Dalles, $5 plus $0.50 per ox.
  Cash and nickel-unit fractions are deducted exactly; exact cash accepted;
  no payment when declined or unaffordable. Road is 100 miles; rafting
  remains the other choice. This uses the fidelity-audit target formula.
- Dialogue: 54 original short conversations in 54 on-demand sectors; 3
  per place, independently cycled and reset for each journey. 51 are
  available at the 17 pre-victory locations; 3 valley lines are present
  but not reachable through normal victory flow. Newly written rather
  than a verbatim copy of MECC dialogue.
- Graves: when the entire party dies, choose one of three epitaphs.
  A separate record type in the protected score journal saves the leader's
  name, mile, source segment, branch and remaining distance. Future parties
  can encounter the latest valid grave on the same route once per journey.
  The old death illustration is retained. Older score records still read.
  The journal is append-only with commit byte last; interrupted records
  are ignored. No erase command or new flash region. Only the latest grave
  is displayed; no free-text epitaph entry or multi-grave listing yet.
- Audio: two short period-style POKEY melodic cues on normal landmark
  arrivals; option 5 in Change Pace toggles these cues for the session.
  Existing hunting/rafting sound effects retained. These are simplified
  melodic excerpts, not a recreation of the original full music catalogue;
  no new title, death or victory-specific music in this build.
- Boot selection menu identifies v0.9.9d.

IMPLEMENTATION
Dialogue at sectors 1680-1733; grave code at 1734-1741, Walla art at 1742+
within the game-data area. All old landmark assets unchanged except the
trail map, which now includes the optional detour. Existing victory artwork,
Mainframe payload and history pages retained. New build assertion prohibits
route extension code from overlapping scores at $1B00-$1B6D.

BUILD
Install Python 3 and Pillow. Extract into a dedicated directory. Run
  python pack_cart.py
Both .car images are written into the parent directory. No playable disk
build is provided; the staging ATR is internal. The archive includes source,
assets, builders and test logs. Older tests/logs retained as historical
material; some old tests have superseded expectations.

TESTS (actual assembled CPU code; OS, video, POKEY and NOR mocked)
  python test099d.py --old
  python test099d.py --new
  python test099c2b.py
  python test099c2.py
  python test099c2a_visual.py
  python test_combined.py
  python test_history.py
The listed targeted checks passed for both boot banks. New tests include
both route choices, new fort store/bitmap/map, toll edge cases, all dialogue
sectors, grave load/save, correct branch, score coexistence, interrupted
writes and music end/mute. The full mainframe successful journey also passed.
Full graphical journey, PAL/NTSC actual audio/visual rendering and physical
flash are not independently certified. The game remains a release candidate.

IMPORTANT: new downloadable images have blank flash journals. Back up an
existing cartridge image before replacing it. Old journal data may be
retained by preserving the reserved flash region ($40000-$4FFFF ROM offset,
excluding 16-byte CAR header) using appropriate tools; do not flash blindly.
