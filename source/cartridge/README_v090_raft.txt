The Oregon Trail Atari 8-bit v0.9 rafting prototype

Start with the graphical game. At The Dalles, choose Continue on trail,
then select 1 to raft, 2 to take the existing overland route, or 3 to return.
Press SPACE on the rafting instructions (ESC returns). Steer horizontally
with joystick 1. The raft stays at rows 14-15 while the river scrolls down.
Rocks and banks cause collisions and deduct up to 20 lb of food per impact.
A short collision cooldown prevents continuous loss every update. The
100-mile route takes nominally 35 seconds on PAL or NTSC; the game charges
2 days of normal travel supplies on completion and uses the existing victory
screen. Overland travel has its existing mechanics and no additional toll.
There is no abort during an active rafting run in this prototype.

Build: python pack_cart.py (Python 3). This invokes the resident/hunting
and rafting assemblers and outputs two MaxFlash 1 MiB cartridges to the
source directory's parent. The generated ATR is an INTERNAL staging image,
not a complete disk edition. Cartridge sectors 1041-1064 hold the rafting
module, and sector 1065 holds the unchanged final title-logo sector, relocated
from sector 196 to free space for the resident module loader. The disk release
will require a new allocation or second side. The v0.8.2.2 disk is unaffected.

Memory: rafting module at $8400; font $9000; background $9400;
double buffers $9800/$9C00; display list $A000. RAM requirement unchanged.

Tests: python raft_test.py after building. Both cartridge boot configurations,
opening logo bytes, route menu, cancel paths, steering, scroll completion,
collision food loss, victory, display restoration and overland path tested
using mocked Atari OS/CPU harness. All 329 previous text strings and 59
artwork/packed payload files were compared byte-for-byte (strings by value)
against v0.8.2.2. Actual ANTIC/GTIA rendering, joystick feel, audio and real
clock timing require Altirra/hardware testing. This is a prototype, not a
completed advanced river mechanics or branching milestone.
