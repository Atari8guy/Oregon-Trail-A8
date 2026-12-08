# The Oregon Trail A8

An independent 6502 assembly adaptation for the Atari 8-bit XL/XE family, celebrating two eras of *The Oregon Trail*. Definitive release: December 2026 — cartridge v1.0 and disk v1.1.

## Features

- 1985-style graphical journey with illustrated landmarks, resource management, trading, river crossings, animated hunting and Columbia River rafting.
- 1978 Mainframe Edition with a 64-column amber terminal, original-style timed shooting and turn-based travel.
- Seven-chapter history of the game, persistent high scores and tombstones.
- 64 KB RAM target; no VBXE or U1MB needed.
- Two 1 MB MaxFlash cartridge formats, or two enhanced-density disks with single- and dual-drive support.

## Play

| Distribution | Files |
| --- | --- |
| Cartridge v1.0 | [Standard MaxFlash (type 42)](release/Oregon_Trail_A8_v100.car) · [New MaxFlash (type 75)](release/Oregon_Trail_A8_v100_MaxFlash_New.car) |
| Disk v1.1 | [Disk 1 — Boot](release/Oregon_Trail_A8_v110_D1_Boot.atr) · [Disk 2 — Journey](release/Oregon_Trail_A8_v110_D2_Data.atr) |
| Documentation | [Illustrated player manual (PDF)](release/Oregon_Trail_A8_v110_Player_Manual.pdf) · [Release notes](docs/Release_Notes.txt) |

Use an Atari XL/XE with 64 KB RAM and BASIC disabled, or an emulator configured accordingly. Use a keyboard and joystick in port 1. For cartridge play, choose the matching cartridge format. For disk play, remove the cartridge and boot Disk 1. With two drives, mount writable Disk 2 in D2 before booting; with one drive, leave D2 disabled and insert Disk 2 when prompted. A graphical journey normally needs only the initial disk swap. Back up writable media to preserve scores and tombstones. No mid-journey saves are implemented.

## Repository layout

```text
README.md                  Project overview
release/                   Original definitive release files and checksums
source/cartridge/          Cartridge assembly, native assets, build and test scripts
source/disk_v110d/         Disk loader, sector layout, tests and supporting files
source/                    Baseline media and disk build logs
docs/                      Build guides, release notes, regression report
screenshots/               Selected native artwork previews
```

The original source ZIPs are retained in `release/` for archival use. The expanded sources preserve their original internal layout. Historical tests and optional art tools may require old baselines or original local paths; they are not prerequisites for rebuilding the final media.

## Build from source

Python 3 is required; optional art tools and tests use Pillow, NumPy, ReportLab or py65. Use a scratch copy of the source tree, since build scripts write generated media and may overwrite save records.

From the repository root, on a fresh copy:

```sh
cd source/cartridge
python pack_cart.py
cd ../disk_v110d
python make_disk.py
```

Both builders write their final media into `source/`. The disk builder uses the standard v1.0 CAR in that directory. The intermediate staging ATR is not the playable disk release. For additional details see [cartridge build guide](docs/Cartridge_Build.md) and [disk build guide](docs/Disk_Build.md).

## Testing

See the [regression report](docs/Regression_Test_Report.txt) and the original test scripts and logs. Automated CPU/SIO tests covered both game editions, complete scripted journeys, both drive configurations, route alternatives, artwork and save persistence. PAL/NTSC flags and clocks were modeled; these are not full video emulation or physical 1050 timing tests. Physical hardware compatibility remains independently unverified.

To verify the original release files on a system with `sha256sum`:

```sh
cd release
sha256sum -c Oregon_Trail_A8_v110_SHA256.txt
```

## Credits and rights

Original OREGON creators: Don Rawitsch, Bill Heinemann and Paul Dillenberger. The January 1978 BASIC listing was published in *Creative Computing*, May/June 1978. The 1985 design was developed at MECC under R. Philip Bouchard. Further historical references are included in the game and source.

This is an independent Atari adaptation, not an official MECC product. No open-source license has been assigned to this package. Original names, game designs, reference artwork and other third-party materials may be subject to rights held by their respective owners. Review permissions before making the repository public or redistributing it. See [RIGHTS.md](RIGHTS.md).
