THE OREGON TRAIL v0.9.2 - Integrated Columbia River rafting
64 KB Atari XL/XE, MaxFlash 1 MiB cartridge (types 42 and 75).

At The Dalles choose Continue on trail, then choose rafting or overland.
SPACE/RETURN begins the river sequence; ESC returns to the trail menu.
Use arrow keys or joystick 1. LEFT/RIGHT steer; UP slows/drifts back;
DOWN speeds up/drifts ahead. After the third sign, steer toward the two
white winding wheel tracks on the black right-hand bank. No landing
strip/dithering; the seven-position safe landing window is unchanged.
Route: 180 miles; signs at 60, 120 and 160 miles. Nominal time to route
limit is 60 seconds NTSC, 61.2 seconds PAL, excluding crash pauses;
landing can occur earlier, and speed controls change the time.

The rafting module operates on the actual party and inventory; it never
resets them. Rock and bank collision loss rules are retained. Successful
landing advances to the existing Oregon victory screen and adds 180
miles; an unsuccessful landing returns surviving party members to The
Dalles, retaining losses and allowing a retry or overland travel. Both
completed attempts consume two days of normal rations/health costs (if
anyone survives). Cancelling before starting does not incur costs. The
ordinary 100-mile overland route remains unchanged. If everyone dies,
the existing loss screen takes precedence.

Build from this directory: python pack_cart.py. It writes both v092 CAR
files in the parent directory. The v090_raft.atr file is an internal
staging image ONLY, not a playable disk release. Rebuilding requires
Python 3. Artwork generation additionally uses Pillow and NumPy; the
compiled artwork files are already included. If regenerating artwork,
replace the rraftart through rfoamart data in raft.asm with raft_art.inc.

Tests: python integrated092_test.py (uses shared MiniCPU harness from
 diagonal_test.py). The older standalone test entry point is not valid
for this integrated game; other historical tests are retained for
reference. CPU tests mock the OS, raster timing, and audio. Tested actual
CAR bank mapping, startup, both pre-raft cancellation paths, successful
and unsuccessful landings, live food/cash/party data, two-day charge,
mileage, ordinary overland alternative, and font restoration. Verified
321 resident text strings and 59 prior artwork/packed files are identical
to the v0.9 full-game source; non-landing rafting sprites and background
are identical to v0.9.1.3. Both CAR headers and checksums verified.
Actual Altirra or real-hardware rendering, audio and a complete journey
from Independence remain to be tested.
