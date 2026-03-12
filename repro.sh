#!/usr/bin/env bash

set -u

OLD_REF="github:Effect-TS/tsgo/bd1258197942f077785183d8246ad9429a6902ea"
NEW_REF="github:Effect-TS/tsgo/b5d333304d4e47d8530195aa439620e713228aeb"

old_bin="$(nix build --no-link --print-out-paths "${OLD_REF}#effect-tsgo")/bin/tsgo"
new_bin="$(nix build --no-link --print-out-paths "${NEW_REF}#effect-tsgo")/bin/tsgo"

mkdir -p dist
rm -f dist/tsconfig.tsbuildinfo

run_step() {
  local label="$1"
  shift

  echo "=== ${label} ==="

  local output
  output="$("$@" 2>&1)"
  local status=$?

  printf '%s\n' "$output"
  echo

  RUN_OUTPUT="$output"
  RUN_STATUS=$status
}

assert_contains() {
  local needle="$1"
  if [[ "$RUN_OUTPUT" != *"$needle"* ]]; then
    echo "Expected output to contain: $needle" >&2
    exit 1
  fi
}

run_step "old tsgo" "$old_bin" --build tsconfig.json --pretty false
if [[ $RUN_STATUS -eq 0 ]]; then
  echo "Expected old tsgo to fail" >&2
  exit 1
fi
assert_contains "Cannot find name 'box'"

run_step "new tsgo without --force" "$new_bin" --build tsconfig.json --pretty false
if [[ $RUN_STATUS -eq 0 ]]; then
  echo "Expected new tsgo without --force to keep failing because of stale tsbuildinfo" >&2
  exit 1
fi
assert_contains "Cannot find name 'box'"

run_step "new tsgo with --force" "$new_bin" --build tsconfig.json --pretty false --force
if [[ $RUN_STATUS -ne 0 ]]; then
  echo "Expected new tsgo with --force to pass" >&2
  exit 1
fi

echo "Reproduced: stale tsbuildinfo diagnostics survive the upgrade until --force is used."
