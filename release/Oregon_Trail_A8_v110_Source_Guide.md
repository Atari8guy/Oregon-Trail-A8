# Disk v1.1 source and maintenance

The cartridge remains v1.0. Its original source archive and technical source guide are included. The disk source archive contains the original cartridge source and baseline CAR, the disk assembly and builder, the previous regression baselines, and test logs.

## Build

Extract the disk source ZIP into a new directory. From its `disk_v110d` directory run `python make_disk.py` with Python 3; the builder uses `../Oregon_Trail_A8_v100.car` and writes final `Oregon_Trail_A8_v110_D1_Boot.atr` and `Oregon_Trail_A8_v110_D2_Data.atr` to the parent. The directory name is retained for continuity with the regression suite. Build in a scratch directory: generated Disk 2 has blank saves. See `FINAL_BUILD.log` and the included RC report for reproducibility and verification.

## Implementation map

- `make_disk.py`, `layout.py`: sector mapping, ATR headers, disk-specific patches and invariants against the cartridge ROM.
- `disk_boot.asm`: resident boot loader, $0700–$08FF.
- `disk_swap.asm`: mapping table $0400–$047F, disk manager $0480–$067F and probe buffer $0680–$06FF. Cassette operation is unsupported.
- `disk_scores.asm`, `disk_graves.asm`: persistent score and grave overlays. Primary and backup records occupy Disk 2 sectors 1036–1039; identity sector 1040. The game verifies saves by reading back records.
- `trail.asm`, `reference_assets`, `mainframe/`: game engine reference, bitmap comparisons, Mainframe generator/runtime and tests. See the original cartridge source archive for the full game assets and build tools.
- `migrate_saves.py`: migrate four save sectors from an earlier v1.1a/b Disk 2 onto a fresh v1.1c/d/1.1 Disk 2. Use copies and a new output filename.

Disk 1 holds resident segments, Mainframe and history; Disk 2 holds live graphical gameplay assets and save records. The bitmap reader verifies identity once per uninterrupted compressed stream, retries a transient read after re-verification, and prompts after persistent failure. Both disks use standard enhanced-density geometry.

## Validation

Run `python test_disk.py`, `python test_single.py`, `python test_dual_recovery.py`, `python test_disk_assets.py`, `python test_disk_assets.py --single`, and `python test_read_optimization.py` in `disk_v110d`. Additional journey commands are listed in the included RC test report. The final disk version changes only the label; the final smoke tests and build results are included. The historical v1.1d logs refer to the release-candidate baseline. CPU/SIO models are not physical timing validation. The tests require the Python 6502 emulator dependency `py65` where imported by the test harness.
