THE OREGON TRAIL v0.9.8.4 - Travel presentation and victory
Build: python pack_cart.py (Python 3 and Pillow). Target 64 KB Atari XL/XE,
BASIC disabled, 1 MiB MaxFlash cartridge types 42 and 75.

Brown fort/building walls use PF2; the original white roof and pole remain.
Three single-scanline PMG players draw red and white stripes and a blue canton
at the moving building's pole. PMG hides for replacement event icons and is
restored/disabled when the normal scene/menu changes. Flags are stylized tiny
icons, not a literal 30-star 1848 flag. Static travel maps and glyph data now
load from logical sectors 1600-1608 while display DMA is disabled.

Travel event messages retain the bordered narrative, with a separate white
on black RETURN prompt above the status panel and SPACE prompt below it.
SPACE acknowledges and resumes travel; RETURN opens the options menu.
The required Y/N question for repairing a broken wagon and landmark-arrival
questions still use their original choices. Ordinary travel SPACE advances;
RETURN or other pause keys open options. Hunting intro SPACE starts;
RETURN or ESC cancels without consuming time or ammunition.

Dedicated Willamette Valley arrival art (new native ANTIC E bitmap at logical
sector 1610) has a green valley, blue winding river, purple mountains and
pines. Actual calendar date appears in the white caption band. SPACE alone
continues to existing results and high scores. The original 17 landmarks,
map, portrait and history article are preserved. Mainframe payload unchanged.

Tests: python test0984.py, python test_history.py, python test_menu0983.py,
python test096.py, python test095.py, python test_combined.py. Both ROM banks
passed. Hunting controlled hit test using HuntMixin and CartCPU passed for
both banks, with the existing 100 lb carry limit and post-hunt map. Adapted
integrated092_test.py passed landing and missed landing cases; its final
additional overland-choice test exceeded the run limit. Separate final-mile
arrival tests passed for both banks. All tests are CPU/OS mocks, not actual
ANTIC/GTIA or POKEY emulation; check flag positioning, colour, scrolling and
visual transitions in Altirra. Full start-to-finish graphical journey not
retested. Source changes in assembled hunt/raft/history module addresses
reflect the rebuilt resident engine; no intended changes to their art or
logic. Original legacy test scripts may still expect older menu/event flows.
