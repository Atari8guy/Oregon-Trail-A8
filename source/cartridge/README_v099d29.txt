THE OREGON TRAIL A8 - v0.9.9d29
Integrated d28 standalone hunting engine into the last approved full-game
cartridge (d7). The former d8/d9 hunting art is superseded.
Two MaxFlash 1 MiB CAR types: 42 and 75; identical ROM payloads.
Hunting module: 29 sectors at 1802-1830, RAM $8000-$8E7F.
Region fonts: eight sectors each at 1831-1838 (plains) and 1839-1846
(mountains), loaded into $9000-$93FF. No resident RAM overwritten.
The old staging-image hunting sectors are preserved in legacy_hunt.bin.
Normal spawn roll: 5/8 rabbit, 2/8 deer, 1/8 bison/bear. The test-only
forced large animal encounter is disabled. All d28 graphics and gait
records are retained. One hunt costs one day; maximum carry 100 lb and
remaining wagon capacity apply. Existing cartridge flash journal unchanged.
Build from this directory with python pack_cart.py. Outputs in parent.
The ATR created by pack_disk.py is an internal staging image, NOT a disk release.
Regression tests (Python with numpy/Pillow where required):
  python test_d29_cart.py
  python test_d29_collision.py
  python test_d29_obstacles.py
  python test099d7_art.py
  python test_history.py
Earlier tests retained for reference, some assume older hunting layout.
CPU tests mock Atari OS and video; Altirra/physical hardware testing required.
Fresh cartridge downloads have blank flash journals. Back up previous CAR
images with saved high scores and graves before replacing or reflashing.
