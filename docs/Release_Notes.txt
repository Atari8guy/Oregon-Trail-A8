THE OREGON TRAIL A8 — DEFINITIVE RELEASE 1.1 — DECEMBER 2026
Cartridge v1.0 / Disk v1.1

Both distributions include the 1985 Graphical Edition, the 1978 Mainframe
Edition and the seven-chapter historical article. Atari XL/XE, 64 KB RAM,
BASIC disabled. Keyboard and joystick port 1. No VBXE or U1MB required.

CARTRIDGE: use v100.car (MaxFlash type 42) or v100_MaxFlash_New.car (type 75).
These are unchanged from the approved v1.0 release. No disk required.
Back up your existing writable cartridge to preserve the flash journal.

DISK: remove the cartridge and boot the v110_D1_Boot.atr image in D1:.
Two drives: mount writable v110_D2_Data.atr in D2: before cold boot.
One drive: disable D2:, insert writable Disk 2 in D1: when prompted and
press RETURN. Leave Disk 2 inserted throughout a graphical journey.
Follow prompts when switching to the Mainframe Edition or history.
Both disks are 1,040 sectors, 128 bytes per sector (130 KiB enhanced density).
No DOS or high-speed drive modification required. Do not eject during I/O.

UPGRADING: Disk 2 from v1.1c or v1.1d is byte-identical to the fresh final
image before saves; keep your populated Disk 2. Fresh media have blank
records. Earlier a/b save records can be migrated using migrate_saves.py
in the disk source archive; work on copies. No mid-journey save feature.

FINAL VALIDATION: the v1.1 boot image is the v1.1d RC with one byte changed
(offset 10505, ASCII d to space) in the version label. Disk 2 is identical.
Final dual/single-drive CPU smoke tests passed. The RC report records eight
scripted complete journeys, asset comparisons and save tests. CPU models
are not full PAL/NTSC video emulation or physical drive tests; real hardware
compatibility and drive timing remain unverified. User approved v1.1d.

See the illustrated manual and source guides for controls and build details.
Independent Atari adaptation; not an official MECC product. Check applicable
rights and permissions before public redistribution. No third-party rights
are granted by this package.
