THE OREGON TRAIL - 1978 TEXT EDITION, Atari 8-bit v0.2

Source: Creative Computing, May/June 1978, vol. 4 no. 3,
printed pp. 137-139 (PDF pages 139-141), OREGON version 01/01/78.
Original programming: Bill Heinemann (1971); supporting research
and materials: Don Rawitsch and MECC staff, as credited in the listing.
This is an independent native 6502 adaptation of the supplied listing.

Load Oregon_Trail_Text_1978_v02.xex with Altirra or an Atari DOS
binary loader. Use a 48K or 64K Atari configuration, BASIC disabled.
No VBXE or extra RAM needed by the program. 48K is the intended target;
real machine and full ANTIC emulation have not yet been tested.
Keyboard: enter numbers or words, then RETURN. BACKSPACE deletes
within the current input line. Type the indicated shooting word rapidly.
Answer YES or NO to instructions and funeral/replay prompts.

64 columns x 24 rows, 320x192 mode F bitmap; 5x8 character cells.
Software-rendered uppercase terminal font and rotating LMS scroll. v0.2 uses two aligned display lists at $6400 and $6500, switches via OS VBI, and uses a spare bitmap row for scrolling. Bitmap rows are at $7000, $8000 and $9000. No gameplay changes in this revision.
Amber palette is an approximation dependent on the Atari video standard
and emulator palette. No graphical game code has been changed.

Build with Python 3: python generate.py; python font.py; concatenate
 game.inc runtime.asm font.inc into texttrail.asm; python build.py.
The assembler has no external dependencies. The source archive contains
both the generated assembly and the generation scripts. Run python test.py
and python video_test.py and python journey_test.py for headless CPU tests. preview.py uses Pillow.
Tests emulate CPU instructions, keyboard CIO and the random register;
not ANTIC video timing, POKEY randomness, or actual keyboard timing.

Implemented: 1847 start, $700 budget, five supply categories, oxen
quality, 50 bullets per dollar, timed shooting words and skill levels,
alternating fort offers at 2/3 value, rations, 14-day travel, rider encounters,
16 event categories, illness and doctor bills, mountain and blizzard events,
arrival and death/funeral ending, replay. Arrival date and unused food
are calculated from the last turn's fractional distance (integer-rounded).

Differences from the printed listing: this is a first playable port, not
an exact line-for-line BASIC conversion. Uses integer arithmetic instead
of CDC BASIC floating point, rounded mileage probability tables, shortened
or rephrased text, corrected calendar dates, saturating inventory losses,
and simplified some encounter/illness details. Keyboard timing uses Atari
clock ticks rather than CDC CLK. No persistent high scores, which were not
in the source listing. The text mode will be integrated with the graphical
cartridge after the standalone port has been verified.
