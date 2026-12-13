# Sourced by a DOS program's build scripts (SOURCE/build.sh, SOURCE/test/unit/run.sh):
#   . lib/doslib/doslib.sh
# DOSLIB is the folder of the lib relative to SOURCE; the DOSLIB_* lists hold the sources
# of each module with that prefix, so a script picks the modules it links:
#   LIB="$DOSLIB_CORE $DOSLIB_PLATFORM $DOSLIB_DOS"
# DOSLIB_WATCOM_SH is the Open Watcom helper (compile, objs) to source for a target build.
DOSLIB=${DOSLIB:-lib/doslib}
DOSLIB_WATCOM_SH=$DOSLIB/tools/watcom.sh

DOSLIB_CORE="$DOSLIB/core/code_page.cpp $DOSLIB/core/crc32.cpp $DOSLIB/core/error.cpp $DOSLIB/core/ini.cpp
  $DOSLIB/core/name_list.cpp $DOSLIB/core/progress.cpp $DOSLIB/core/str.cpp $DOSLIB/core/text.cpp"
DOSLIB_PLATFORM="$DOSLIB/platform/file_system.cpp $DOSLIB/platform/file_tree.cpp $DOSLIB/platform/text_output.cpp"
DOSLIB_STDIO="$DOSLIB/platform/stdio_text_output.cpp"
DOSLIB_DOS="$DOSLIB/platform/dos/bios_clock.cpp $DOSLIB/platform/dos/bios_keyboard.cpp $DOSLIB/platform/dos/dos_idle.cpp
  $DOSLIB/platform/dos/dos_screen.cpp $DOSLIB/platform/dos/dos_speaker.cpp $DOSLIB/platform/dos/dos_text_output.cpp
  $DOSLIB/platform/dos/int33_mouse.cpp"
DOSLIB_WIN32="$DOSLIB/platform/win32/console_break.cpp $DOSLIB/platform/win32/console_keyboard.cpp
  $DOSLIB/platform/win32/console_screen.cpp $DOSLIB/platform/win32/win32_clock.cpp $DOSLIB/platform/win32/win32_idle.cpp"
DOSLIB_WATCOM="$DOSLIB/platform/watcom/dos_file_system.cpp"
DOSLIB_NET="$DOSLIB/net/byte_sink.cpp $DOSLIB/net/file_sink.cpp $DOSLIB/net/ftp_client.cpp"
DOSLIB_UI="$DOSLIB/ui/canvas.cpp $DOSLIB/ui/list_cursor.cpp"
DOSLIB_TESTING="$DOSLIB/testing/scripted_keyboard.cpp $DOSLIB/testing/screen_dump.cpp"
DOSLIB_HOST="$DOSLIB/testing/host/fake_file_system.cpp $DOSLIB/testing/host/minitest.cpp"
DOSLIB_HOST_MAIN="$DOSLIB/testing/host/test_main.cpp"
