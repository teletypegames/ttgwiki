# TTGWIKI – the Teletype Games wiki on DOS

TTGWIKI reads the public pages of the [Teletype Games wiki](https://wiki.teletypegames.org) on DOS (`TTGWIKI.EXE`, mTCP over a packet driver) and on Windows 95 and later (`TTGWIKIW.EXE`, Winsock, in a console window). A DOS machine cannot speak HTTPS, so the wiki-exporter of the Teletype Games FTP server exports the wiki as plain text files, and the FTP server ([infra/ftp-server](https://git.teletypegames.org/infra/ftp-server)) shares them over anonymous, read-only FTP, next to [WEDOS](https://git.teletypegames.org/dos/we-dos)'s store. TTGWIKI downloads a page when it is read and keeps it, so a page read once can be read again offline; `F6` (or `TTGWIKI SYNC`) downloads every page. `F3` (or `TTGWIKI FIND`) searches the text of every page, and the screen can be 50 rows tall (`ROWS=50`).

```
 wiki.teletypegames.org (Grav)
        │  /custom/sitemap.json, /custom/page.json (inside the wiki's docker network)
        ▼
 wiki-exporter (infra/ftp-server) at start, then every 15 minutes
        │  WIKI.INI, EN/INDEX.TXT, EN/FILES.LST, EN/P0000001.TXT, EN/WORDS_A.TXT, ... HU/...
        ▼
 FTP (infra/ftp-server)        ftp://ftp.teletypegames.org/WIKI, anonymous, read-only
        │
        ▼
 TTGWIKI.EXE / TTGWIKIW.EXE    CACHE\EN\..., CACHE\HU\... next to the executable
```

Only the public pages are exported: a page that is login-protected on the wiki (or sits under one) never leaves the server.

![TTGWIKI reading a page in DOSBox](screenshot.png)

## Files

| File | Purpose |
|---|---|
| `TTGWIKI.EXE` | The program for DOS (16-bit, 8086, about 95 KB). |
| `TTGWIKIW.EXE` | The same for Windows 95 and later (32-bit console program). |
| `TTGWIKI.CFG` | The settings (optional: without it the defaults below are used). |
| `CACHE\` | *Made at runtime*, next to the executable: the downloaded pages, a folder per language. It can be deleted at any time. |
| `SOURCE/` | The client's source (C++, Open Watcom), in layers (see [Structure](#structure)). |

## Installation

- **With WEDOS**: install `TTGWIKI` (DOS) or `TTGWIKIW` (Windows) from the [WEDOS](https://git.teletypegames.org/dos/we-dos) program store. An update keeps `TTGWIKI.CFG` and the downloaded pages (WEDOS keeps the files it did not install).
- **By hand**: unzip `TTGWIKI-<version>.zip` (or `TTGWIKIW-<version>.zip`) from the [releases](https://git.teletypegames.org/dos/ttgwiki/releases), for example to `C:\TTGWIKI`.

The DOS build needs a packet driver and mTCP's configuration (`MTCPCFG`, filled in by mTCP's `DHCP.EXE`), as WEDOS does; see WEDOS's README for DOSBox and for real machines. In a DOS window of Windows 95/98 Windows owns the network card: use `TTGWIKIW.EXE` there.

## Usage

```
TTGWIKI                    browse the wiki
TTGWIKI SYNC [lang]        download every page of a language, to read them offline
TTGWIKI SHOW route [lang]  print a page as plain text: TTGWIKI SHOW /dos/gmenu > PRN
TTGWIKI FIND words [lang]  list the pages that have every word: TTGWIKI FIND game menu
```

**The contents** list the pages as a tree, with the date of their last change. A page that has no translation is shown in the language it is written in, marked with that language (`[en]`).

| Key | |
|---|---|
| Up/Down/PgUp/PgDn/Home/End | select a page |
| Enter | read it |
| typing | search the titles (and the routes), ignoring case and accents; Backspace deletes, Esc clears |
| F3 | search the text: type words, Enter lists the pages that have every one of them; Esc goes back to every page |
| F2 | the other language |
| F5 | look for a new export |
| F6 | download every page of the language |
| Esc | quit |

**The reader** shows a page as the wiki has it: headings, lists, code blocks, quotes and tables, in colors.

| Key | |
|---|---|
| Up/Down/PgUp/PgDn/Home/End | scroll |
| Tab / Shift+Tab | select the next / previous link; the status line tells where it goes |
| Enter | follow the link (a web link is only shown: open it on another machine) |
| Backspace, Left | back to the page before |
| F2 | the same page in the other language |
| F5 | look for a new export |
| Esc | back to the contents |

**The text search** (F3, `FIND`) finds the pages that have every word typed, as a word or as the start of one (`dos` finds DOSBox too), ignoring case and accents. Words of one or two letters are left out. It downloads only the word files of the words' first letters (a few KB to 25 KB each) and keeps them like the pages, so a search that was made once, or after F6, works offline too.

At start, and on F5, TTGWIKI reads `WIKI.INI` from the server. When its generation is the one already on the disk, nothing else is downloaded. When it is new, the new page list comes, and the pages on the disk that changed are deleted, so they are downloaded again when they are read. When the server cannot be reached, TTGWIKI shows the error and works from the disk.

## Settings: TTGWIKI.CFG

`TTGWIKI.CFG` is read from the folder of `TTGWIKI.EXE`.

| Key | Default | |
|---|---|---|
| `SERVER` | `ftp.teletypegames.org` | the FTP server of the export |
| `PORT` | `21` | |
| `USER`, `PASSWORD` | `anonymous`, `ttgwiki@` | |
| `PATH` | `/WIKI` | the folder of the export on the server |
| `LANG` | `EN` | the language at start: `EN` or `HU` |
| `CODEPAGE` | `437` | the code page of the screen: `437` (US), or `852` (Central European, with every Hungarian letter). In 437 the letters it lacks become a near one (ő → ö, ű → ü). |
| `CACHE` | `CACHE` next to the executable | where the pages are kept |
| `ROWS` | the rows the screen has | `50`: a tall screen, 80x50 on a VGA (80x43 on an EGA; a CGA or a monochrome card stays at 25), and a console window of 50 rows on Windows if the screen can show it. `25`: 80x25. Without it TTGWIKI uses the rows the screen has (after `MODE CON LINES=50` it is 50 too). The screen gets back its own rows when TTGWIKI quits. |

## The export

The export is written by the `wiki-exporter` service of the Teletype Games FTP server ([infra/ftp-server](https://git.teletypegames.org/infra/ftp-server), `exporter/`), which shares it as `ftp://ftp.teletypegames.org/WIKI`. The format (`WIKI.INI`, `INDEX.TXT`, `FILES.LST`, the pages, the word files) is described in that repo's README.

## Building

The build needs [Open Watcom v2](https://github.com/open-watcom/open-watcom-v2) (the `ow-snapshot.tar.xz` release). Unpack it to `~/.local/opt/watcom`, or set `WATCOM`, then:

```sh
SOURCE/build.sh
```

| | DOS: `TTGWIKI.EXE` | Win32: `TTGWIKIW.EXE` |
|---|---|---|
| Code | 16-bit, 8086, large model | 32-bit, 386, Windows 95 and later |
| Entry | `SOURCE/main_ttgwiki.cpp` | `SOURCE/main_ttgwikiw.cpp` |
| Network | mTCP (`SOURCE/MTCP`) over a packet driver: `platform/dos/mtcp_network` | Winsock 1.1: `platform/win32/winsock_network` |
| Screen, keys | video memory, BIOS (`lib/doslib/platform/dos`) | a console screen buffer of its own (`lib/doslib/platform/win32`) |

## Structure

The code is in layers; each one uses only the ones below it, and only through their interfaces (`SOURCE/lib/doslib/tools/check_layers.py` checks the includes):

| Folder | Layer |
|---|---|
| `SOURCE/model` | The data and its rules, no I/O: `Config`, `WikiInfo` (WIKI.INI), `Manifest` (FILES.LST), `PageIndex` (INDEX.TXT), the lines of a page (`page_line`: styles, links), `History`, the title search, the text search (`WordQuery`: the query and the word files). |
| `SOURCE/repository` | Interfaces of the storage: the export on the server (`RemoteWiki`), the pages on the disk (`PageStore`), a page read a line at a time (`PageSource`), a word file read a line at a time (`LineFile`). Their implementations: `repository/ftp` and `repository/fs`. |
| `SOURCE/service` | What TTGWIKI does: `SyncService` (the export and the disk in step: a new generation deletes the changed pages and word files, a file is downloaded when it is needed and checked against FILES.LST), `ReaderService` (the page being read) and `SearchService` (the text search). |
| `SOURCE/controller` | The browser (`BrowserController`: the contents and the reader) and the command line (`CliController`). |
| `SOURCE/view` | The screens and the command line output. |
| `SOURCE/platform` | `exeDir` and the network adapters (mTCP, Winsock). |
| `SOURCE/app` | `runTtgwiki`: puts the layers together for a machine. |
| `SOURCE/lib/doslib` | [DOSLIB](https://git.teletypegames.org/libs/doslib) as a git subtree, shared with WEDOS, GMENU and BMAGIC: strings, INI, CRC-32, the code pages, the FTP client, the screen and the keyboard, the file system, the test helpers. |

The rules of the code (C++98 for Open Watcom, interfaces, names, format) are in `SOURCE/lib/doslib/README.md`.

## Tests

- `SOURCE/test/unit/run.sh`: the client's unit tests on the host with its C++ compiler, on a fake server and an in-memory disk: the models, the page reader, the sync (a new generation, a bad checksum, an export that changed under a download, offline), the text search, and the browser with scripted keys, also on 50 rows. It checks the layers first.
- `SOURCE/test/run.sh`: the exporter writes a small export from a fake wiki (`fixture.py` of the exporter in [infra/ftp-server](https://git.teletypegames.org/infra/ftp-server); `EXPORTER` points at its `exporter/` folder, by default the workspace's `infra/ftp-server/exporter`), `SOURCE/test/ftpserver.py` shares it on the host as `WIKI`, and TTGWIKI.EXE runs in a headless DOSBox Staging: it prints pages, downloads them all, searches the text, follows a new export, prints Hungarian in code page 852, reads offline, and browses with a test build (`build.sh test`) that takes its keys from `TESTKEYS` and saves the screen when they run out, also with `ROWS=50`. `SOURCE/test/runw32.sh` does the same with TTGWIKIW.EXE under Wine, from the command line.

```sh
PYTHON=/path/to/python-with-pyftpdlib SOURCE/test/run.sh
PYTHON=/path/to/python-with-pyftpdlib SOURCE/test/runw32.sh    # needs Wine
```

## Releases

Woodpecker (`.woodpecker/warp.yaml`, a `platform: dos` marker) runs the pipeline the WarpEngine of teletypegames.org serves, with the commands of the [dos-tools](https://git.teletypegames.org/build/dos-tools) builder image (Open Watcom, DOSBox Staging, Wine, clang-format): on every push `dos-check` (the code style and the unit tests on the host) and `dos-build` (`TTGWIKI.EXE` from `SOURCE/main_ttgwiki.cpp`, `TTGWIKIW.EXE`, the Win32 build, from `SOURCE/main_ttgwikiw.cpp`, by the image's fixed Open Watcom calls). The pipeline runs no script of this repo: `SOURCE/build.sh`, the layer check and the end-to-end tests (`SOURCE/test/run.sh`, `SOURCE/test/runw32.sh`) are for local runs. The `vX.Y.Z` tag of a release publishes a Gitea release with `RELEASE_NOTES.md` as its text, `TTGWIKI-vX.Y.Z.zip`, `TTGWIKIW-vX.Y.Z.zip` and the two executables, and publishes the release to the WarpEngine catalog, whose DOS directory feed is WEDOS's store: the engine puts both builds there (without `TTGWIKI.CFG`). What a release holds is the `dos` block of `we.metadata.json`.

A release is a raised version: raise `version` in `we.metadata.json` together with `Version` in `SOURCE/app/version.h` (the two have to match), and push it to master. The pipeline tags the commit `vX.Y.Z` itself, and that tag's pipeline makes the release. A push that leaves the version as it is only builds and tests; a tag made by hand still works, but has to match the version. Off master a push builds a `dev-` version, which never reaches the store.

```sh
# edit we.metadata.json and SOURCE/app/version.h, then
git commit -am "Version X.Y.Z"
git push origin master
```

## License

TTGWIKI uses the [mTCP](http://www.brutman.com/mTCP/) TCP/IP library by Michael B. Brutman, which is GPLv3, so TTGWIKI is GPLv3 too (see `LICENSE`).
