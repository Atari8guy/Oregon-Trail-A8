THE OREGON TRAIL v0.9.7 - History reader

Based on v0.9.6. Select option 3 at the main menu to read the supplied
history article. SPACE or right arrow advances; left arrow (or <) goes
back; ESC returns to the menu. The final page also returns on SPACE.
21 pages are rendered in the standard Atari font with decorative borders.
The complete user-supplied text and source URLs are stored in history.txt.
Only typographic dashes, Markdown emphasis and line wrapping are adapted.
The historical claims were supplied by the user and were not independently
fact-checked. The page files are loaded on demand from cartridge sectors.

Option 2 names the 1978 Mainframe Edition but still opens the existing
placeholder. Integration of the separately tested text game remains a
future milestone. The graphical edition and optional D2 score disk are
unchanged outside the main menu and dispatch code. 64 KB RAM; cartridge.

Build: python pack_cart.py
History test: python test_history.py
Tests cover cartridge bank 0 and 127, all pages, forward/back/ESC, final
page exit, and graphical edition selection. Real ANTIC rendering is not
tested here. The full graphical journey was not rerun.
