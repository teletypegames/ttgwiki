#!/bin/sh
# CI: compiles every DOSLIB source with Open Watcom for both targets, with the flags the
# dos builder uses for a program: a 16-bit real-mode DOS build (wpp, large model) of all
# but platform/win32, and a Win32 console build (wpp386) of all but platform/dos.
# Nothing is linked: a program links the modules it needs. WATCOM: default /opt/watcom.
set -eu
cd "$(dirname "$0")/.."
export WATCOM="${WATCOM:-/opt/watcom}"
for b in arml64 binl64 armo64 bino64; do
  [ -x "$WATCOM/$b/wpp" ] && { PATH="$WATCOM/$b:$PATH"; break; }
done
command -v wpp >/dev/null || { echo "ci_watcom: Open Watcom not found in $WATCOM" >&2; exit 1; }
DOS_FLAGS="-0 -ml -oh -ok -os -s -ei -zp2 -zm -we -zq -bt=dos -i=$WATCOM/h"
WIN32_FLAGS="-bt=nt -3r -mf -oh -ok -os -s -ei -zp4 -zm -we -zq -i=$WATCOM/h -i=$WATCOM/h/nt"
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
sources() { find core net platform ui testing -name '*.cpp' -not -path 'testing/host/*' -not -path "platform/$1/*" | sort; }
n=0
for s in $(sources win32); do
  wpp "$s" $DOS_FLAGS -nm="$(basename "${s%.*}" | cut -c1-24)" -fo="$OUT/d_$(echo "${s%.*}" | tr / _).obj"; n=$((n + 1))
done
for s in $(sources dos); do
  wpp386 "$s" $WIN32_FLAGS -nm="$(basename "${s%.*}" | cut -c1-24)" -fo="$OUT/w_$(echo "${s%.*}" | tr / _).obj"; n=$((n + 1))
done
echo "ci_watcom: $n compilations ok"
