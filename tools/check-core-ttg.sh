#!/bin/sh
# Fails when the general code refers to the TTG-specific part: anything outside ttg/ (and
# tools/) naming a path through ttg/ or a symbol with the TTG prefix (ttg_, TTG_, Ttg).
# ttg/ may use the general code, never the other way round.
set -eu
cd "$(dirname "$0")/.."
hits=$(grep -rnE --exclude='*.md' --exclude-dir=.git --exclude-dir=ttg --exclude-dir=tools --exclude-dir=build \
  '(^|[^A-Za-z0-9_])(ttg/|ttg_|TTG_|Ttg[A-Z.])' . || true)
if [ -n "$hits" ]; then
  echo "check-core-ttg: the general code must not refer to ttg/:"
  echo "$hits"
  exit 1
fi
echo "check-core-ttg: ok"
