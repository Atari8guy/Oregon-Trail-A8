THE OREGON TRAIL A8 v0.9.9.1 - combined cartridge integration
Both 1 MiB MaxFlash variants, CAR types 42 and 75, identical ROM payloads.
Approved d29 graphical engine retained byte-for-byte except the menu version
and four Mainframe loader operands. Both boot banks change one entry byte.
Approved 0991c Mainframe payload: $1800-$7FF5, 26614 bytes, loaded from
sectors 2497-2704 (ROM $50000-$567FF), padded to 208 sectors. Bitmap RAM
$8000-$A13F and display lists $7E00/$7F00. The old Mainframe region remains
untouched, but is no longer used. Resident loader $0700-$08FF and session
score backup $0A80-$0AF0 stay clear of the new payload. ESC and declining
replay jump to the existing resident return loader $08A0. The exit message
now reads ESC RETURNS TO THE MENU. These are the only differences from the
approved standalone Mainframe executable. Flash journal $40000-$4FFFF
is unchanged. Fresh cartridges have blank journals; preserve old CAR images.

BUILD: python pack_cart.py (outputs two CAR files and internal staging ATR
in the parent directory). The staging ATR is NOT a playable disk release.
The included mainframe/texttrail.asm is the canonical assembled source.
The legacy payload is retained for bytewise preservation.

VERIFICATION: both headers/checksums, identical ROM payloads, exact
comparison with d29 outside nine menu/loader bytes and new allocation,
exact comparison with 0991c except two exit addresses and exit message.
CPU-modeled tests: both boot banks passed combined entry, exact payload,
Return-only title, three instruction pages, purchases, travel, ESC, session
scores, history, death, replay, NO return, graphical selection. Both banks
passed repeated hunts, normal encounters, eight walking directions, carry
limit, day accounting, score save and cold reload; history navigation.
Standard type passed score/grave coexistence, route-sensitive encounter,
interrupted grave write; new type passed score/grave coexistence/cold reload.
Full integrated journey test did not finish in the available test window;
not counted as passed. Altirra and hardware testing remain outstanding.
Tests model CPU/OS/ANTIC/NOR behavior, not cycle-accurate hardware.
Relevant tests: test_combined.py, test_d29_cart.py, test_history.py,
test_0991_journal.py, test_0991_journal_quick.py. Older tests may expect
previous version layouts. Mainframe standalone tests are retained for
reference; exits in this build require the cartridge return loader.
