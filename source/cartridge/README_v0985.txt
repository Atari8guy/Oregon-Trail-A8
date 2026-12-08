THE OREGON TRAIL A8 v0.9.8.5 — FLASH HIGH SCORES (experimental hardware build)
64 KB XL/XE, BASIC off, 1 MiB MaxFlash CAR types 42 and 75. Based on v0.9.8.4.

Cartridge saves no longer require a disk drive. The three graphical-edition
high scores and their Independence Rock engravings are restored automatically.
Only new qualifying scores cause a write. The high score screen reports saving
as enabled (cartridge); a write failure leaves the new scores available in RAM.
An emulator or ROM-only adapter can reject writes. Its apparent enabled status
at startup only means journal space exists, not that programming was verified.

Implementation: 64 KiB reserved at ROM offsets $40000-$4FFFF, eight 8 KiB
banks $20-$27. 1,024 64-byte slots. First byte programmed first, marker at
byte 63 programmed last after readback of the payload. On boot the most recent
committed record with valid signature, checksums, terminators and descending
ranking is restored. Torn or corrupt records skipped. No sector or chip erase
commands are issued. Journal exhaustion gracefully falls back to RAM; a new
flash image starts with an empty journal. Reflashing may erase existing scores.
AMD/SST-style byte programming from RAM uses unlock addresses in the reserved
region ($45555 and $42AAA), interrupts and display DMA disabled temporarily.
Tested with a NOR command-state CPU model, not on an actual flash cartridge.

Altirra: boot the appropriate CAR; no ATR in D2 is needed. Complete a successful
journey qualifying for a score, then check H in the graphical occupation menu.
Cold restart; verify scores persist. To persist outside the current emulator
session, use Altirra's save cartridge image command (menu wording varies by
version), then reopen the modified CAR. Keep the original CAR as a backup.
Real hardware: test on a spare reprogrammable MaxFlash cart, not a valuable
multi-game cartridge. Do not power off during the short save operation.

Disk distribution: existing scores_io.asm and make_score_disk.py are retained
for a future writable disk build. The current pack_disk.py builds an INTERNAL
staging ATR only, not a playable disk release. No disk image is released here.
Old D2 score data is not automatically imported into the new cart journal.

Build: python pack_cart.py (outputs in parent directory). Tests:
python test_flash0985.py (both boot banks, AMD/SST unlock address masks, program
busy delay, rankings, cold reboot, read-only, partial writes, corruption,
rollover, journal full, engraving, no modifications outside save region).
python test0984.py (graphical event/hunt/arrival/score regression, flash model).
python test_history.py; python test_combined.py (all chapters and mainframe).
Historical test096.py belongs to the former disk-save cartridge backend.
68 binary assets matched v0.9.8.4 byte-for-byte; only score overlay and references
changed in game ROM. No complete graphical journey or real hardware test run.
