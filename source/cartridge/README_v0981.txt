THE OREGON TRAIL v0.9.8.1 - History chapter selection

Option 3 opens the original introduction. SPACE or joystick 1 FIRE opens
chapter selection. Choose 1-7 to jump to a section; SPACE/FIRE begins the
first chapter from the contents screen. SPACE/FIRE continues through the
article in sequence. BACKSPACE goes to the preceding page, or to contents
from a chapter's opening page. BACKSPACE from contents returns to the
introduction. At the final page, SPACE/FIRE returns to contents. ESC always
returns to the cartridge main menu. Previous arrow/RETURN shortcuts remain.
FIRE uses an edge latch so holding it does not skip pages.

All 21 original article bodies are byte-identical; only the footers changed.
The new chapter menu is a separate 22nd page. The history viewer occupies
four sectors starting at logical sector 1430; menu at 1424-1429. The only
changes to resident ROM code are three loader operand bytes. Both games,
existing high score system, and other assets are unchanged.

Build: python pack_cart.py. Test: python test_history.py. Both bank variants
pass CPU/OS mock tests for chapter links, forward/back, FIRE edge detection,
ESC and graphical selection. Actual video and input timing need Altirra
verification. Full game playthroughs were not rerun for this revision.
