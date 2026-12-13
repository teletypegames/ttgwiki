#!/bin/sh
# Unit tests on the host: every layer above the platform (model, repositories on a fake
# disk, services, controllers, views), with the host's C++ compiler (CXX), DOSBox not
# needed. ./run.sh [name] runs the tests whose name contains name.
set -e
cd "$(dirname "$0")/../.."
. lib/doslib/doslib.sh
SOURCES="$DOSLIB/core/*.cpp $DOSLIB/net/*.cpp $DOSLIB/ui/*.cpp $DOSLIB/platform/file_system.cpp $DOSLIB/platform/file_tree.cpp
         $DOSLIB/platform/text_output.cpp $DOSLIB/testing/scripted_keyboard.cpp $DOSLIB/testing/screen_dump.cpp
         $DOSLIB/testing/host/*.cpp $DOSLIB/test/*.cpp
         model/*.cpp repository/*/*.cpp service/*.cpp controller/*.cpp view/*.cpp app/*.cpp test/unit/*.cpp"
python3 $DOSLIB/tools/check_layers.py .
$DOSLIB/tools/host_test.sh build/unit/tests $SOURCES
