THE OREGON TRAIL A8 — VERSION 1.0 — December 2026
Two game editions and a seven-chapter history on one 1 MiB cartridge.

Install the CAR type matching your emulator or MaxFlash cartridge: 42 original,
75 newer. Use a 64 KB or greater Atari XL/XE configuration with BASIC off.
Joystick in port 1 recommended for graphical hunting and rafting. No disk drive
needed. The ATR produced by the source build is NOT a playable disk edition.

Release baseline: user-approved v0.9.9.2a. Menu label only, seven ROM bytes
changed; both headers/checksums validated; payloads identical. User reports
successful playthroughs of both editions and reading the historical article
on the combined cartridge before the final barter wording change. CPU model
v1.0 tests: both boot banks, exact Mainframe payload, instruction pages,
purchases, travel, ESC, session scores, history, death/replay and graphical
entry. No new cycle-accurate emulator or physical hardware test performed.
Physical flash programming, timing and final display remain subject to actual
hardware verification. Fresh images have blank journal banks; back up saves.

See the illustrated player manual, SOURCE_GUIDE.md, and test_v100.log.
Known adaptation limits: 1978 fixed-point arithmetic, nominal PAL/NTSC timing,
14-second shooting cap, integer purchases and adjusted calendar; some original
probabilities are approximated. Graphical edition is a recreation, not a
byte-identical port. Disk edition planned for a separate milestone.
Final barter regression: all 14 offer prompts and 28 accept/decline outcomes
plus two no-offer outcomes per boot bank match v0992a exactly. See
`test_v100_barter.log`. This optional comparison needs the prior CAR image.
