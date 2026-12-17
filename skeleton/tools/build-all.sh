#!/usr/bin/env bash
# Build every app in the repository: app/Software/Apps/*-CMake.
#
# Needs UNA_SDK pointing at the SDK root and an arm-none-eabi toolchain on PATH.
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1

if [ -z "${UNA_SDK:-}" ]; then
  echo "UNA_SDK is not set; point it at the SDK root" >&2
  exit 2
fi

mkdir -p app/Output
fail=0
n=0
for d in app/Software/Apps/*-CMake; do
  [ -f "$d/CMakeLists.txt" ] || continue
  n=$((n + 1))
  echo "== building $d"
  cmake -G "Unix Makefiles" -S "$d" -B "$d/build" >/tmp/cfg.log 2>&1 \
    || { tail -30 /tmp/cfg.log; fail=1; continue; }
  cmake --build "$d/build" -j"$(nproc)" >/tmp/build.log 2>&1 \
    || { grep -E "error|Error" /tmp/build.log | head -30; fail=1; }
done

[ "$n" -gt 0 ] || { echo "no app under app/Software/Apps/*-CMake" >&2; exit 1; }
[ "$fail" = 0 ] && echo "BUILD OK ($n apps)"
exit $fail
