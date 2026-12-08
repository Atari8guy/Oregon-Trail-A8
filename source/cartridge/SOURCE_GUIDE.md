# The Oregon Trail A8 v1.0 — source and maintenance guide

## Reproducible build
Use Python 3, from the extracted source directory. `python pack_cart.py` assembles the resident game and overlays and writes the two 1 MiB CAR images into the parent directory. The assembler in `build.py` is purpose-built for the project; no external assembler or original Apple II ROM is required. The canonical native assets and precompiled regional hunting data are bundled. Some optional art tools and tests require Pillow and NumPy (`python -m pip install pillow numpy`). The staging ATR generated in the parent is an internal sector container, not a playable disk release. Do not distribute it as the disk edition.

`python test_v100.py` validates the release headers, exact equality between cartridge payloads, blank journals, and both initial banks using the CPU/OS model. If the previous v0992a CARs are present in the parent, it also checks the exact version-label-only diff. `python test_history.py` tests chapter navigation. Other historical tests and their logs are kept for reference; some require previous CARs or old memory layouts. `test_combined.py` also has a long seeded journey test; it was not rerun to completion for v1.0. No cycle-accurate hardware simulation is claimed.

## Source map
| File | Responsibility |
|---|---|
| `trail.asm` | Main graphical engine, menus, date and journey state, health, inventory, stores, river crossings, barter, map, dialogue, scoring and display routines. |
| `cart_boot.asm`, `cart_loader.asm` | Bootstrap both MaxFlash power-on banks; RAM-resident banked sector reader and mode-switching trampoline. |
| `build.py`, `pack_disk.py`, `pack_cart.py` | Two-pass assembler, staging asset layout, overlay assembly, final bank layout and CAR headers. |
| `hunt.asm`, `hunt.bin`, `region_fonts.bin` | Final d28-derived hunting engine and two regional fonts. `hunt.bin` is the bundled canonical padded module; rebuild carefully using the matching symbols and `integrate_d29.py` notes. |
| `raft.asm`, `build_raft.py`, `raft_art.inc` | Columbia River module, native art, steering and collision. |
| `scores_flash.asm`, `graves_flash.asm`, `highscores.asm` | Append-only persistent scores and grave writer, validation and top-ten display. |
| `mainframe/texttrail.asm` | Canonical integrated 1978 engine. `mainframe/generate.py`, `runtime.asm`, `font.py`, `game.inc`, `font.inc` document its generation; the integrated exit trampoline and menu message must be retained if regenerating. |
| `history.txt`, `make_history.py`, `history_view.asm` | Seven-chapter historical feature, pagination and navigation. |
| `asset*.bin`, `packed*.bin`, `overlay*.bin`, `walla_*`, `victory_*` | Approved native graphics and palette/PMG data. `pack_approved_art.py` packs these without requantizing. |
| `symbols.txt`, `cart_symbols.txt`, `hunt_symbols.txt`, `raft_symbols.txt`, `mainframe/symbols.txt` | Generated assembler labels for diagnosis. |

## Memory and cartridge design
The 1 MiB payload is split into 128 banks of 8 KiB. Both CAR formats contain identical ROM bytes; type 42 uses the original MaxFlash configuration, type 75 the newer configuration. Boot code is mirrored in banks 0 and 127. The resident loader occupies $0700-$08FF; session score backup is $0A80-$0AF0. The bank window is $A000-$BFFF; on-demand reads temporarily overlay this RAM and restore it before returning. The graphical engine has resident blocks beginning at $0B00, $2000 and $A200; consult the symbol map for exact boundaries. Overlays reuse the graphics memory only when appropriate: hunt code $8000-$8E7F, regional font $9000-$93FF, background $9400, double buffers $9800/$9C00, display list $A000; rafting has its own overlay and display setup. The Mainframe loads $1800-$7FF5 from ROM $50000-$567FF; display lists $7E00/$7F00 and circular bitmap $8000-$A13F. It exits through resident $08A0, not the OS.

## Persistent data
ROM offsets $40000-$4FFFF (banks $20-$27) are reserved exclusively for the append-only flash journal. 128-byte modern records contain score or grave data, checksums and a commit byte programmed last. Older 64-byte score records can be read. No erase operation is performed by the game. A blank journal offers up to 512 modern slots shared by both record types. A full/read-only or failed journal can prevent persistence; do not promise physical compatibility without testing. Fresh release images are blank. Use copies of valuable images, and do not overwrite a user's saved cartridge without backup.

## Release invariants
v1.0 is the approved v0.9.9.2a with a padded `v1.0` menu string (same allocated length). Only seven payload bytes differ. All program instructions, assets, historical text, flash format, and trade directions are unchanged. Maintain this baseline for bug fixes. `README_v0991.txt`, `README_v099d29.txt`, `README_v0992a.txt`, and the Mainframe README record prior implementation and verification details; older notes can describe obsolete limits or standalone exits. The final player manual takes precedence for player-facing instructions.

## Acknowledgements and distribution
Independent Atari adaptation of the original OREGON and MECC's 1985 design. Original creators: Don Rawitsch, Bill Heinemann and Paul Dillenberger. The 1978 BASIC source appeared in Creative Computing, May/June 1978, pp. 137–139; the 1985 design was produced by MECC under R. Philip Bouchard. The game includes its own historical bibliography. The project is not an official MECC product. No third-party trademark, artwork or software rights are granted by this archive; verify permissions before public distribution. The release is supplied for the user's own testing and use. No new license has been assigned.

Optional baseline test: `python test_v100_barter.py` compares every offer and accept/decline outcome with v0992a (the prior standard CAR must be in the parent directory). Both boot banks passed. The illustrated manual can be regenerated using `make_manual_v100.py` with ReportLab, Pillow, and the indicated locally installed DejaVu fonts. Font files are not distributed.
