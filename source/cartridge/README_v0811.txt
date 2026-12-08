THE OREGON TRAIL v0.8.1.1 — Abandoned wagon message fix
The custom travel font replaces glyph 11 (the + sign) with scenery data.
Both abandoned-wagon rewards now have a separate plain-text line, either
FOUND 1 WHEEL. or FOUND 20 LB FOOD. No simulation or artwork changes.
Build: python pack_disk.py; python pack_cart.py.
Test: python text0811_test.py. Both outcomes checked on the disk CPU model
and both cartridge startup variants, including glyph codes, side borders,
rewards and dismissal. Actual video rendering is not tested.
