/*
   TTGWIKI.EXE: the DOS machine (mTCP, video memory, BIOS keyboard). The test build
   (build.sh test) takes the keys from TESTKEYS and saves the screen to SCREEN.BIN when
   they run out.
*/

#include <stdlib.h>

#include "app/ttgwiki.h"
#include "lib/doslib/platform/dos/bios_keyboard.h"
#include "lib/doslib/platform/dos/dos_screen.h"
#include "lib/doslib/platform/stdio_text_output.h"
#include "lib/doslib/platform/watcom/dos_file_system.h"
#include "lib/doslib/testing/scripted_keyboard.h"
#include "lib/doslib/testing/screen_dump.h"
#include "lib/doslib/ui/keys.h"
#include "platform/dos/mtcp_network.h"
#include "platform/exe_dir.h"

/* The screen is saved when the keys run out; then Esc until TTGWIKI ends (the reader
   needs one to get back to the contents, the contents one to quit). */
class DumpAndEsc : public ScriptEnd {
public:
  DumpAndEsc( Screen &screen, FileSystem &fs ) : screen_( screen ), fs_( fs ), dumped_( false ) {}
  unsigned scriptEnded() {
    if ( !dumped_ ) dumpScreen( screen_, fs_, "SCREEN.BIN" );
    dumped_ = true;
    return KeyEscCode;
  }

private:
  Screen &screen_;
  FileSystem &fs_;
  bool dumped_;
};

int main( int argc, char *argv[] ) {
  static MtcpNetwork network;
  static MtcpClock clock;
  static DosFileSystem fs;
  static DosScreen screen( DosScreen::KeepMode );
  static StdioTextOutput out;
#ifdef TEST
  static DumpAndEsc end( screen, fs );
  static ScriptedKeyboard keyboard( getenv( "TESTKEYS" ), end );
#else
  static BiosKeyboard keyboard;
#endif
  static char selfDir[128];
  exeDir( argv[0], selfDir, sizeof( selfDir ) );
  Machine machine = { network, clock, fs, screen, keyboard, out, selfDir };
  return runTtgwiki( machine, argc, argv );
}
