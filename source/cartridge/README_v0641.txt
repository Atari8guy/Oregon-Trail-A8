THE OREGON TRAIL v0.6.4.1 — three-colour Classic trail map
64 KB XL/XE, BASIC disabled. Boot ATR in D1 or insert MaxFlash type 42/75 CAR.
Classic trail menu option 3 opens the map. Black outlines and dotted trail,
white land, blue water and last-reached-landmark marker. The footer names
that landmark. Press a key to return. Map is schematic, not a geographic projection.
All 17 landmark assets and their compressed streams are byte-identical to v0.6.4.
No gameplay changes. Map has one fixed palette (two entries share the blue value).
Disk uses sectors through 910 of 1040, leaving 130 sectors (16.25 KiB) at end.
Build: python prepare_art.py (Pillow and numpy), python pack_disk.py,
python pack_cart.py. Assembler included. Map source: map_art.py.
Test: python integration_test.py, python cart_test.py. Tests mock OS and video;
actual ANTIC rendering requires emulator or hardware verification.
