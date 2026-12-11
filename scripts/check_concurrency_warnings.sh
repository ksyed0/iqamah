#!/usr/bin/env bash
# Fail CI when an xcodebuild log contains Swift concurrency warnings from this repo's own code.
#
# Why: xcpretty prints warnings but exits 0, so Sendable / actor-isolation warnings scrolled past
# unnoticed in CI and only surfaced in the Xcode Cloud archive (which uses a newer compiler).
# These become hard errors in Swift 6 language mode, so we keep the tree at zero.
#
# Usage: scripts/check_concurrency_warnings.sh <xcodebuild-log> [more logs...]
# Missing logs are skipped (e.g. the watchOS log only exists on the Debug matrix leg).
set -u

PATTERN=': warning: .*(Sendable|actor-isolated|actor isolation|global actor|data race|Swift 6)'
# Third-party packages (swift-syntax, snapshot-testing, ...) are not ours to fix.
EXCLUDE='/SourcePackages/|/checkouts/|\.build/checkouts/'

found=0
for log in "$@"; do
  [ -f "$log" ] || { echo "skip: $log not found"; continue; }
  hits=$(grep -E "$PATTERN" "$log" | grep -v -E "$EXCLUDE" | sed -E 's/\x1B\[[0-9;]*m//g' | sort -u)
  if [ -n "$hits" ]; then
    found=1
    echo "::error::Swift concurrency warnings in $log (these are errors in Swift 6 mode):"
    echo "$hits" | while IFS= read -r line; do echo "  $line"; done
  fi
done

if [ "$found" -ne 0 ]; then
  echo "::error::Fix the warnings above. Typical fixes: add Sendable to the type, avoid capturing non-Sendable self in @Sendable closures, or use the async API instead of a completion handler."
  exit 1
fi
echo "No Swift concurrency warnings."
