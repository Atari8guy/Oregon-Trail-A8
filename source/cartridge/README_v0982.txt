THE OREGON TRAIL v0.9.8.2 - History navigation polish

History article repaginated to 22 pages plus the chapter menu. All pages
reserve one blank row and three footer rows; page counts removed.
SPACE/FIRE: next, BACKSPACE: back, Atari console SELECT: chapter menu,
ESC: cartridge main menu. SELECT and FIRE are edge-triggered; SELECT
on the chapter menu does nothing. All article content is retained.
History pages now occupy logical sectors 1434 onward. The history reader
remains at 1430-1433. Both game engines and non-history ROM bytes unchanged.
Build: python pack_cart.py. Test: python test_history.py.
CPU tests passed on both boot banks, including every chapter, every page,
SELECT from each chapter and introduction, held SELECT, FIRE, BACKSPACE,
ESC and return to graphical selection. Video and actual console hardware
input still need Altirra/real hardware validation. Full journeys not rerun.
