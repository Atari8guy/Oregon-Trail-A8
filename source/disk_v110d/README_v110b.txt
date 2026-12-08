THE OREGON TRAIL A8 — v1.1b SINGLE-DRIVE TEST BUILD
==================================================
Based on the approved v1.1a disk release and frozen v1.0 cartridge.
Use BOTH new v1.1b disk images; earlier images lack the new media IDs.

SINGLE DRIVE (Altirra or one 1050)
1. Select a 64K XL/XE, no cartridge, BASIC disabled.
2. Enable D1 only. Mount the new Boot ATR in D1; disable/unmount D2.
3. Cold boot. The loader detects whether D2 has the matching Data disk.
4. When asked INSERT DISK 2 IN D1 - RETURN, eject the Boot disk and
   mount the new Data ATR in D1. Make it writable. Press RETURN.
5. When asked for Disk 1, put the Boot ATR back in D1 and press RETURN.
   Booting needs several swaps because the resident data, font and save
   overlays reside on different disks. Later swaps depend on the game.
6. Do not swap while the drive is busy or unless prompted. If the wrong
   disk is inserted, the prompt repeats without reading gameplay data.
   Read errors on game sectors also repeat the prompt to retry.

TWO DRIVES
Mount Boot in D1 and writable Data in D2 BEFORE cold boot. A matching
Data disk in D2 selects dual-drive mode; otherwise single-drive mode
is selected. The selected mode persists until cold boot. Correct media
in both drives means no swap prompts during normal operation.

SAVES
Records and backups are at Data sectors 1015-1018, as in v1.1a. The new
Data disk starts blank. Do not use an old Data ATR directly. To migrate
existing v1.1a saves, the included migrate_saves.py copies only those
four sectors into a new output image; keep the original backups.
If a save cannot be written, the score screen reports a save error and
session scores remain in memory. The tombstone writer refuses invalid
records and does not overwrite unrecognized media; it has no separate
on-screen write-protect notification yet. Mid-journey saves are not
implemented. These ATRs contain raw sectors, not DOS files.

WHAT CHANGED
Disk 1: boot sector loader, menu version, and five unused legacy hunting
sectors repurposed for the resident swap manager. The current hunting
engine remains in its existing location. Disk 2: media ID at sector 1021,
and score/grave disk I/O overlays use the selected drive. All other
logical game sectors match v1.0 byte-for-byte. The private swap prompt
uses a ROM-font ANTIC display list and preserves game screen contents.
The loader occupies application workspace $0480-$06FF (BASIC disabled;
no OS floating-point routines used) in addition to $0700-$08FF.

VALIDATION
CPU model with mocked SIO/CIO and simulated keyboard events: dual-drive
boot, single-drive boot, wrong media, retry after transient read failure,
both menu paths and Mainframe travel/return, history, scores, tombstones,
cold reboot, mirror recovery, write protection. Both modes tested for
all 17 landmark illustrations and map positions, Walla Walla/victory,
and both hunting region fonts. All other logical sectors binary-checked.
Not tested in Altirra or on a physical drive in this environment.
The bootstrapping read of the new resident helper can still give a normal
OS boot error if the boot disk itself cannot be read. Full disk journeys,
rafting, physical timing and loading-speed optimization remain pending.

BUILD
From disk_v110b: python make_disk.py (uses ../Oregon_Trail_A8_v100.car).
Tests: python test_disk.py; python test_single.py; python test_dual_recovery.py;
python test_disk_assets.py; python test_disk_assets.py --single.
