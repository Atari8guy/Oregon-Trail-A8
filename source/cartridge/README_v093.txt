THE OREGON TRAIL A8 v0.9.3 (cartridge only, 64 KB XL/XE)

South Pass fork: direct Green River route 100 miles, or Fort Bridger
57 miles then 80 miles to Green River. Direct route omits the fort.
These distances are provisional game values. The Dalles rafting and
existing overland route are unchanged.

River depths persist for each day at each crossing. Kansas 2-5 ft,
Big Blue 1-4 ft, Green 3-6 ft, Snake 4-7 ft. Widths unchanged.
Fording fails with probability depth/8. Floating fails with probability
6/16 if below 3 feet, 2/16 otherwise; Snake adds 2/16. Ferry $10 and
1-6 day quote unchanged. Waiting advances the date and rerolls depth.
Failure loses 40-103 lb food (limited to actual stock), may lose an ox,
and harms one party member by 30 points. A fatality is named on the
report. Otherwise one additional randomly selected loss may occur:
20-83 bullets, clothing, ox, wheel, axle or tongue, all stock-limited.
No changes to crossing animation assets.

Memory: 6 extra logical sectors at 1114-1119 in the cartridge, loaded
into $1800-$1AFF. Single-scanline PMG data occupies $1B00-$1FFF;
no resident code uses the PMG data area. Cartridge extension is not
available in the internal disk staging image; do not distribute as ATR.

Build: python pack_cart.py (writes ROMs in parent directory).
Tests: python test093.py; python integrated092_test.py.
CPU tests mock OS/video/sound; no full ANTIC video or real hardware tests.
