THE OREGON TRAIL A8 — v1.1d DISK PERFORMANCE TEST
================================================
Atari XL/XE, 64K, BASIC disabled, no cartridge. Standard 1050-compatible
130 KiB enhanced-density disks. No high-speed drive modification needed.

UPDATING FROM v1.1c
Replace ONLY Disk 1 with v1.1d_D1_Boot.atr. Disk 2 is byte-for-byte
identical to the original v1.1c Data image; keep your existing writable
Disk 2, including its high scores and tombstones. The included fresh
Disk 2 is provided for new players. Its saves are blank.
Do not replace your populated data disk with the fresh one.

SINGLE DRIVE
Boot Disk 1 in D1. When prompted, insert writable Disk 2 and press
RETURN. Leave Disk 2 in the drive for the entire graphical journey.
Disk 1 is needed again when switching to Mainframe/history; follow the
prompts. Do not eject a disk during disk activity.

TWO DRIVES
Mount Disk 1 in D1 and writable Disk 2 in D2 before cold boot.
No swaps are required with correct media in both drives.

TECHNICAL CHANGES
The initial bitmap palette read verifies the disk as before. Subsequent
sectors of the same uninterrupted compressed artwork stream use the
new $0486 continuation entry, retaining the verified media identity.
A new independent asset load still checks the disk. If an asset-sector
read fails, the loader re-verifies media and retries that same sector
once without prompting. Persistent errors and wrong media continue to
request operator intervention. The save routines and backup sectors
are unchanged; no new write retries or save-format changes.

The benchmark compares the real v1.1c and v1.1d boot disk bytes with
identical data and CPU/OS models: 17 landmark renders, 1624 -> 944 SIO
commands (41.9% fewer), 726 -> 46 identity reads. This measures commands,
not elapsed physical drive time. No artwork, balance, gameplay or
Mainframe changes. Disk 2 and the original sector layout are unchanged.

BUILD AND TEST
From disk_v110d directory, run python make_disk.py (included v1.0 CAR).
The output ATRs are placed in the parent directory. The included
baseline_v110c_D1.atr is for the optimization benchmark only.
Run python test_disk.py, python test_single.py, python test_dual_recovery.py,
python test_disk_assets.py, python test_disk_assets.py --single,
and python test_read_optimization.py.

CPU/SIO/CIO simulation only. Interactive Altirra, physical drive timing,
full disk-based journey and rafting regression testing remain for the
release candidate. Report any incorrect prompts, blank screens or errors.
