THE OREGON TRAIL v0.6.5 — Classic opening screens
64 KB XL/XE, BASIC disabled. Boot ATR in D1 or insert MaxFlash type 42/75 CAR.
Classic: decorated profession/help/departure screens; departure advice (6),
illustrated party naming (3-colour native bitmap adapted from supplied reference),
and an automatic wagon-loading display (approved Independence illustration, 100 ticks).
No new keypress required after store checkout. Enhanced edition unchanged.
All 17 landmark assets and the map are byte-identical to v0.6.4.1.
Disk uses sectors through 928 of 1040; 112 sectors (14 KiB) remain at end.
Boot loads 186 low sectors and 24 high sectors. Party artwork is sectors 911–928.
Build: python pack_disk.py; python pack_cart.py. Existing packed assets included.
Optional asset regeneration: python prepare_art.py; python prepare_party.py (Pillow/numpy).
Tests: python intro_test.py; python integration_test.py; python store_test.py;
python river_test.py; python video_test.py; python cart_test.py --intro-only.
Full journey tests in test.py and cart_test.py are available but not rerun to completion for this release.
CPU tests mock OS and video; actual ANTIC rendering and loading timing require emulator/hardware verification.
