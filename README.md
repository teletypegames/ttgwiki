# DOSLIB

The code that the Teletype Games DOS programs ([WEDOS](https://git.teletypegames.org/dos/we-dos), [GMENU](https://git.teletypegames.org/dos/gmenu), [BMAGIC](https://git.teletypegames.org/dos/bmagic), [TTGWIKI](https://git.teletypegames.org/dos/ttgwiki)) share, and the rules their code follows. One of the TTG common libs: for TTG's own programs; the WarpEngine dos template (`build/dos-tools`) and the engine never refer to it.

Issues: [Common Libs](https://pm.teletypegames.org/projects/common-libs) (category DOSLIB).
Wiki: <https://wiki.teletypegames.org/development/common-libs/doslib>.

## Using it in a program

Each program has it in `SOURCE/lib/doslib/` as a git subtree of a tagged version, so it builds on its own (also in CI). `ttg-lib` (the ttg Claude Code plugin) does the subtree commands; it puts a lib into `SOURCE/lib/` when the repo has a `SOURCE/` folder:

```sh
ttg-lib add doslib v1.0.0
ttg-lib update doslib v1.1.0
ttg-lib status
```

Never edit `SOURCE/lib/doslib/` in a program: change DOSLIB here, tag it, then `ttg-lib update` in each program.

### Wiring

The program includes the headers through the lib folder (`#include "lib/doslib/core/str.h"`); DOSLIB's own includes are relative. The build scripts source `doslib.sh` for the source lists, one variable per module (with the `lib/doslib/` prefix), and the Open Watcom helper:

```sh
. lib/doslib/doslib.sh
. "$DOSLIB_WATCOM_SH"
LIB="$DOSLIB_CORE $DOSLIB_PLATFORM $DOSLIB_DOS $DOSLIB_WATCOM $DOSLIB_UI $DOSLIB_TESTING"
```

| Variable | Module |
|---|---|
| `DOSLIB_CORE` | `core/`: no I/O |
| `DOSLIB_PLATFORM` | `platform/`: the helpers on the machine interfaces |
| `DOSLIB_STDIO` | `platform/stdio_text_output.cpp`, for host tools |
| `DOSLIB_DOS`, `DOSLIB_WIN32` | the machine implementations of one target |
| `DOSLIB_WATCOM` | the Watcom C library file system, both targets |
| `DOSLIB_NET` | the FTP client |
| `DOSLIB_UI` | `Canvas`, `ListCursor` |
| `DOSLIB_TESTING` | the test-build hooks (`ScriptedKeyboard`, `dumpScreen`) |
| `DOSLIB_HOST`, `DOSLIB_HOST_MAIN` | the host test doubles and test framework, its `main` |

The layer check of a program: `python3 -I lib/doslib/tools/check_layers.py .` from `SOURCE`. The program's `SOURCE/.clang-format` is its own copy of DOSLIB's.

### Contract

DOSLIB asks nothing of the program: there are no symbols to define and no switches. A program picks the modules it links, implements the machine interfaces of `platform/` itself where it needs another one (its own `platform/dos/…`), and gives the implementations to its layers through their constructors.

Its own unit tests run on the host:

```sh
tools/host_test.sh test/build/unit core/*.cpp net/*.cpp ui/*.cpp platform/file_system.cpp platform/file_tree.cpp \
  platform/text_output.cpp testing/scripted_keyboard.cpp testing/screen_dump.cpp testing/host/*.cpp test/*.cpp
```

## Folders

| Folder | What |
|---|---|
| `core` | No I/O at all: strings and 8.3 names (`str`), INI files (`ini`), UTF-8 and code page 437 (`text`), code pages 437 and 852 with one byte a character (`code_page`), CRC-32, `Error`, `NameList`, `Progress`, shell sort. |
| `platform` | The interfaces of the machine: `Screen`, `Keyboard`, `Mouse`, `Clock`, `Idle`, `FileSystem`, `Network`, `Speaker`, `TextOutput`, and helpers on them (`readFile`, `makeFolders`, `removeTree`). |
| `platform/dos` | Their DOS implementations (video memory, BIOS, INT 33h). |
| `platform/win32` | Their Win32 console implementations. |
| `platform/watcom` | The implementations on the Open Watcom C library, for the DOS and the Win32 builds alike (`DosFileSystem`). |
| `net` | The FTP client on `Network`, and the byte sinks of the downloads. |
| `ui` | Drawing on a `Screen` (`Canvas`), the BIOS key codes (`keys.h`), `ListCursor`. |
| `testing` | The hooks of the test builds: `ScriptedKeyboard` (keys from a text), `dumpScreen` (SCREEN.BIN). `testing/host`: test doubles and a small test framework for the unit tests on the host. |
| `test` | The unit tests of DOSLIB. |
| `tools` | `watcom.sh` (sourced by the build scripts), `check_layers.py`, `host_test.sh`, `format.sh`, `check-core-ttg.sh`. |
| `ttg` | the TTG-specific part (empty for now); nothing outside it may refer to it. |

## Layers

A program is built in layers, each using only the ones below it, and only through interfaces:

```
main_*.cpp       the machine: picks the platform implementations, calls app/
app/             puts the layers together (the composition root, a heap object)
controller/      keys and commands -> service calls; returns how a page ends
view/            draws; changes nothing
service/         what the program does
repository/      interfaces of the storage; repository/<kind>/ implements them
model/           the data and its rules, no I/O
platform/        the program's own machine interfaces; platform/dos, platform/win32
lib/doslib/      this library
```

`tools/check_layers.py` checks it (run it by hand; the pipeline does not): which folder may include which (a `folder/*.h` rule means only the interfaces right in that folder, not the implementations below it), that the DOS and Windows headers (`dos.h`, `io.h`, `windows.h`, ...) are only in the platform implementations and `main_*.cpp`, that there is no `goto`, and no `exit()` outside `main_*.cpp`.

Everything above the platform compiles on the host too, so it is unit tested there (`tools/host_test.sh`, each program's `SOURCE/test/unit/run.sh`), on the test doubles of `testing/host`.

## The code

- **C++98, the part Open Watcom compiles**, for `wpp` (16-bit DOS), `wpp386` (Win32) and the host's compiler alike: classes, pure virtual interfaces, references, simple templates. No exceptions, no RTTI, no STL, no `iostream`, nothing of C++11.
- **An interface** is a class with pure virtual methods only, named by what it is (`FileSystem`, `GameRepository`); an implementation is named by how it does it (`DosFileSystem`, `FolderGameRepository`, `FakeFileSystem`). Interfaces have no destructor: objects are never deleted through them, and on 16 bits a virtual or protected one makes every program bigger.
- **Dependencies come in through the constructor**, as references; only `app/` and `main_*.cpp` create the concrete objects.
- **Failures** are a `bool` (or a small enum) and an `Error` that the layers share: the failing layer sets it, the one that started the operation shows it.
- **No global state** outside the platform implementations (a flag an interrupt handler sets) and `main_*.cpp`.
- **Memory**: big buffers are members of the objects `app/` allocates once, or come from `main_*.cpp`; nothing allocates in a loop.
- **Names**: files `snake_case.cpp/.h`, types `PascalCase`, functions and variables `camelCase`, members `name_`, constants `PascalCase` (`enum` or `static const`, no `#define`).
- **Format**: `tools/format.sh` with `.clang-format` (clang-format 18): `f( x )`, `if ( x ) y;`, 120 columns. CI checks it.
- **Comments**: a header says what its interface promises (what it returns, when it fails), and a file format is described where it is read and written; the code itself is named well enough not to need narrating. Why a change was made goes into its commit message.

## Open Watcom notes

- The 16-bit compiler of the large model crashes on a module name longer than 25 characters (its code segment is named after it): `watcom.sh`'s `compile` cuts it to 24 with `-nm`.
- A static object over 32 KB goes into an initialized far segment, that is, into the EXE file. Big objects are allocated on the heap (`app/`), big buffers are plain arrays.
- `-zm` puts every function into a segment of its own, so `option eliminate` drops the ones a program does not use.
- `printf` and the stdio streams cost several KB in a 16-bit program: `Error` and `printTo` use them, so only link them where they are needed (`DosTextOutput` writes without stdio).
- Watcom looks for a quoted include in the current folder before the including file's folder: no two headers of a program may have the same name.

## Releases

Semver tags `vX.Y.Z`, the same as `VERSION`, only on a green pipeline (`.woodpecker.yaml`: the core/ttg check, the code style, the host unit tests and an Open Watcom build of every source for DOS and Win32).

## License

MIT, see [LICENSE](LICENSE).
