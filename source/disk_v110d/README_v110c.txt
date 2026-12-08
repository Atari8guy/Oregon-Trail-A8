THE OREGON TRAIL A8 — v1.1c LOW-SWAP TEST BUILD
================================================
Use both new enhanced-density ATRs together. Atari XL/XE, 64K,
BASIC disabled, no cartridge. Two drives optional.

SINGLE DRIVE
Boot Disk 1 in D1. When prompted, insert Disk 2, make it writable,
and press RETURN. Leave Disk 2 in D1 for the entire Graphical Edition.
The map, landmarks, both hunting regions, rafting, travel graphics,
trading, ending scenes, and save records are all on Disk 2.
Disk 1 is needed for the 1978 Mainframe Edition or historical article;
follow the prompts when switching editions or returning to the menu.
Do not eject a disk during disk activity.

TWO DRIVES
Mount Disk 1 in D1 and writable Disk 2 in D2 before cold boot.
No swaps are required with correct media in both drives.

SAVES
New physical save sectors are 1036-1039 (primary and backup records).
The disk identity is sector 1040. Old Disk 2 images cannot be used
as replacements. To keep old v1.1a/b scores and tombstones, use:
  python migrate_saves.py old_D2.atr new_v110c_D2.atr migrated_D2.atr
Keep the original disks. The migration copies only four save sectors.
Mid-journey save is not implemented.

TECHNICAL
Disk 1 holds boot, resident engine segments, history and Mainframe.
Disk 2 holds 1033 mapped runtime sectors, four save sectors and one
identity sector, leaving two unused sectors. Mapping table occupies
$0400-$047F (cassette workspace; cassette not supported), manager
$0480-$067F, probe buffer $0680-$06FF, boot loader $0700-$08FF.
Only the disk layout, disk reader, save sector addresses, version
and media IDs changed; mapped gameplay assets match v1.0.
No new compression or graphics quality reduction was needed.

VALIDATION
CPU model with mocked SIO/CIO, not actual drive timing or Altirra.
One initial swap and no additional swaps in tested graphical sequences:
all 17 landmark illustrations, all map positions, Walla Walla/victory,
hunting overlay and both fonts, rafting overlay load, saves.
Both editions, history, wrong media, read retries, write protection,
backup recovery and migration also tested. Complete interactive disk
journeys, full rafting gameplay and physical hardware remain unverified.
Loading speed not yet optimized. Disk 1 is still needed when switching
into Mainframe/history. No gameplay changes.

BUILD
python make_disk.py (requires ../Oregon_Trail_A8_v100.car, included).
Tests: python test_disk.py; python test_single.py;
python test_dual_recovery.py; python test_disk_assets.py --single.
