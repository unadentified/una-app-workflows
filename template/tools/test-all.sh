#!/usr/bin/env bash
# Everything that runs without a watch: the host suites, then the bridge if the repository
# carries one. Needs UNA_SDK, because the host suites include SDK headers.
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1

if [ -z "${UNA_SDK:-}" ]; then
  echo "UNA_SDK is not set; the host suites include SDK headers" >&2
  exit 2
fi

if [ -d bridge ]; then
  echo "== bridge"
  (cd bridge && python3 -m unittest discover -s tests -p 'test_*.py')
fi

if [ -d Tests/Host ]; then
  echo "== host"
  cmake -S Tests/Host -B Tests/Host/build -DCMAKE_BUILD_TYPE=Release >/dev/null
  cmake --build Tests/Host/build -j"$(nproc)" >/dev/null
  fail=0
  for t in Tests/Host/build/*_test; do
    [ -x "$t" ] || continue
    echo "-- $(basename "$t")"
    "$t" || fail=1
  done
  exit $fail
fi

echo "no Tests/Host in this repository; nothing to run"
