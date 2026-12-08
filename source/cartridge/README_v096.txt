THE OREGON TRAIL A8 v0.9.6 — persistent high scores
64 KB XL/XE, 1 MiB MaxFlash (CAR types 42 and 75).

Optional saving: attach Oregon_Trail_High_Scores.atr as drive D2: BEFORE a
cold start. Enable writes in your emulator. Leave this same disk attached
while playing. Press H at the occupation menu to see scores and save status.
A qualifying completed journey automatically writes and verifies the table.
Use the same ATR on subsequent sessions. Back up the ATR, and do not replace
it with the blank distributed image after earning scores. In Altirra enable
persistent writes (not virtual/temporary writes) or save the modified disk
image before closing. The ATR is a raw dedicated score disk, not a boot disk,
DOS volume or full-game distribution. No cartridge flash writes are made.
Without a valid D2 disk, scores work in RAM as before. A failed write retains
the current ranking in RAM and displays a save error. A changed disk record
is rejected using the previous checksums. This is not a journaled format;
a power loss during writing could damage the sector, so keep backups.

Format: SD 720 sectors of 128 bytes. Sector 720 begins with OTHS096!, then
27 bytes of names (3 x 9, null terminated), three score low bytes, three
score high bytes, modulo-256 sum and XOR checksums of the 33-byte record.
The code validates the signature, checksums, name terminators and ranking.
The score I/O overlay uses $8E00-$8FFF, shared with inactive engraving code.
A successful save is read back and compared with the live RAM table.

Build: python pack_cart.py; python make_score_disk.py (only for a new blank
score image; refuses to overwrite an existing image). Outputs in parent.
Test: python test096.py; python test095.py; python test093.py.
Tests mock the SIO drive and CPU-level OS/video. Both bank configurations,
read/write/reboot, engraving, absent/foreign/corrupt/read-only/swapped disk,
ranking, scoring and death notices passed. River and ferry regression passed.
Rafting regression exceeded the available test timeout. No actual Altirra
or real hardware verification was performed. All existing artwork, hunting
and rafting source preserved; high-score heading/status intentionally revised.
