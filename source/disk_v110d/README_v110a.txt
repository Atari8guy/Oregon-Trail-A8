THE OREGON TRAIL A8 — v1.1a DISK PROTOTYPE
=========================================
Based on the frozen v1.0 cartridge release. No cartridge is required at runtime.
This is a two-drive enhanced-density prototype, not the final v1.1 disk release.

SYSTEM REQUIREMENTS (target; physical drive/Altirra confirmation pending)
Atari XL/XE, 64 KiB RAM, BASIC disabled, keyboard and joystick. Two Atari
1050-compatible enhanced-density drives, D1: and D2:, or equivalent SIO
emulation. NTSC/PAL as in v1.0. Each ATR has 1040 x 128-byte sectors (130 KiB).
No DOS, VBXE, U1MB or MaxFlash needed.

ALTIRRA
1. Remove any cartridge. Select a 64K XL/XE computer, disable BASIC, and
   enable two disk drives (1050 enhanced density or compatible).
2. Mount Oregon_Trail_A8_v110a_D1_Boot.atr in D1: and
   Oregon_Trail_A8_v110a_D2_Data.atr in D2:. Keep both mounted.
3. Make D2 writable if you want to preserve high scores and graves; D1 can
   be read-only. Use a working copy of D2 and back it up.
4. Cold boot (hold OPTION if using an XL/XE with BASIC enabled by default).
   The disk bootstrap loads the graphical menu; choose 1, 2 or 3 as before.
5. On-demand loads will be slower than a cartridge, especially the initial
   boot, switching to/from Mainframe, and changing landmark illustrations.
   A real 1050 drive should use standard SIO timing; no high-speed SIO
   requirement is built in. If testing first, try accelerated disk I/O in
   Altirra, then repeat with accurate drive/SIO timing.

WHAT IS INCLUDED
Both v1.0 game editions, the historical article, all native graphics,
regional hunting fonts and the rafting overlay. Menu version string is
v1.1a. The cartridge sector API is replaced by ordinary Atari OS SIO.
All active game/data sectors apart from loader, menu label and persistence
modules are byte-identical to the corresponding v1.0 ROM sectors.

SAVES
D2: sectors 1015 and 1016 store scores and the newest grave respectively;
1017/1018 hold duplicate records. Save code validates the record identity
and checksums before writing, writes and reads back primary, then mirrors.
If the primary is invalid, the backup can be loaded. If the disk is read-only,
score display can report a save error and scores remain in RAM for the session.
This is not a mid-journey save feature and does not import cartridge journals.
Use fresh data images for testing and retain working copies with your scores.
Never replace D2 with another disk while the game is running. No single-drive
swapping prompts are implemented. There is no DOS filesystem: these are
custom boot and raw-sector data disks.

VALIDATION
CPU/OS mock: boot, both drive maps, scores and graves after cold reboot,
corrupt primary fallback, write protection, Mainframe exact payload and
instruction paging, purchases and travel, ESC return, score preservation,
history menu, graphical occupation menu, 17 exact decoded landmark bitmaps
and palettes, 17 map position loads, Walla Walla/victory images, both hunting
regional overlays and fonts. No cycle-accurate emulator or physical drive
has been exercised. Full journeys, rafting, real SIO timing and disk error
recovery need further validation. Do not treat this as the final disk release.

NEXT
Test both disks in Altirra (boot, artwork, hunting, switch to Mainframe,
return, history, saves). Then implement a single-drive distribution option
(either disk swapping with media identification or a larger-capacity disk),
run full journey and physical-drive checks, and prepare final disk docs.
