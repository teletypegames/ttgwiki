# Changelog

## 0.3.0 — 2026-11-27

- Text search (F3, or `TTGWIKI FIND words [lang]`) over downloaded word files, also offline
- `ROWS=50` in `TTGWIKI.CFG` for 80x50 on VGA (80x43 on EGA) and a 50-row console on Windows
- The exporter writes the word files next to the pages

## 0.2.1 — 2026-11-25

- Source documentation (Doxygen) with the release in the catalog; the program did not change

## 0.2.0 — 2026-10-14

- The export is in the `WIKI` folder of the Teletype Games FTP server: `PORT=21`, `PATH=/WIKI` by default
- The server side is only the exporter; the FTP server is infra/ftp-server

## 0.1.0 — 2026-10-14

First release: the Teletype Games wiki on DOS and Windows 95+ (TTGWIKIW).

- The page tree with search in the titles, English and Hungarian
- A reader with colored headings, lists, code, quotes and tables, and followable links
- Pages kept on the disk; `TTGWIKI SYNC` (F6) downloads all of them, `TTGWIKI SHOW route` prints one
- Code page 437 or 852
