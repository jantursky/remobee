#!/bin/sh
# Runs the tests and fails when RemoBeeKit line coverage drops below the gate.
# Keychain code needs a real login keychain, so it is not counted.
set -eu
cd "$(dirname "$0")/.."
swift test --enable-code-coverage
json="$(swift test --show-codecov-path)"
mkdir -p coverage
profile="$(dirname "$json")/default.profdata"
binaries="$(find -L "$(swift build --show-bin-path)" -path '*.xctest/Contents/MacOS/*' -type f -perm -111)"
objects=""
for binary in $binaries; do objects="$objects -object $binary"; done
# shellcheck disable=SC2086
xcrun llvm-cov export -format=lcov $objects -instr-profile "$profile" \
  -ignore-filename-regex='/\.build/|/Tests/|/Sources/RemoBee/|TokenStore\.swift' >coverage/lcov.info
awk -F: -v gate="${COVERAGE_GATE:-90}" '
  /^LF:/ { total += $2 } /^LH:/ { hit += $2 }
  END { pct = 100 * hit / total; printf "RemoBeeKit line coverage: %.1f%% (gate %d%%)\n", pct, gate; exit pct < gate }
' coverage/lcov.info
