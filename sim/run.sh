#!/usr/bin/env bash
# Run script (Questa): compiles sim/files.f and runs one test by name.
#
# Usage:   bash sim/run.sh <test_name> [waves] [seed=<n>] [driver_only]
# Example: bash sim/run.sh smoke
#          bash sim/run.sh c2 waves seed=7
#          bash sim/run.sh smoke driver_only
#
# The test is selected with +TEST=<test_name> inside tb_top
# (tests/test_<name>.svh is included by tb_top, not compiled here).
# Works from the repo root, from sim/, and on EDA Playground,
# where all files sit in one folder without sub-folders.

set -eo pipefail

TEST="$1"
if [ -z "$TEST" ]; then
  echo "Usage: bash sim/run.sh <test_name> [waves] [seed=<n>] [driver_only]"
  exit 1
fi

WAVES=0
SEED=1
DEFINES=()
for arg in "${@:2}"; do
  case "$arg" in
    waves)       WAVES=1 ;;
    seed=*)      SEED="${arg#seed=}" ;;
    driver_only) DEFINES+=("+define+DRIVER_ONLY") ;;
    *) echo "Unknown option: $arg"; exit 1 ;;
  esac
done

# Find the repo root (one level above this script), or stay in place on EDA Playground
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$SCRIPT_DIR/../rtl" ]; then
  ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
  FLAT=0
else
  ROOT="$SCRIPT_DIR"
  FLAT=1
fi
FILELIST="$SCRIPT_DIR/files.f"

# Expand one files.f entry (a path or a pattern such as tb/sva/sva_*.sv).
# On EDA Playground only the file name part is used.
expand() {
  local pat="$1"
  [ "$FLAT" = 1 ] && pat="$(basename "$pat")"
  local found=0
  for f in $ROOT/$pat; do
    if [ -f "$f" ]; then echo "$f"; found=1; fi
  done
  [ "$found" = 1 ] || echo "WARNING: skipped, not found: $1" >&2
}

SRCS=()
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"                       # tolerate Windows line endings
  line="$(echo "$line" | sed 's#//.*##' | xargs)"
  [ -z "$line" ] && continue
  while IFS= read -r f; do
    [ -n "$f" ] && SRCS+=("$f")
  done < <(expand "$line")
done < "$FILELIST"

if [ "$FLAT" = 1 ]; then
  INCDIRS=("+incdir+$ROOT")
else
  INCDIRS=("+incdir+$ROOT/tb" "+incdir+$ROOT/tests")
fi

OUT="$ROOT/sim/out/$TEST"
[ "$FLAT" = 1 ] && OUT="$ROOT/out/$TEST"
mkdir -p "$OUT"
cd "$OUT"

echo "=== Compile: ${#SRCS[@]} files, test=$TEST, seed=$SEED, waves=$WAVES ${DEFINES[*]}"
vlib work
vlog -sv -timescale 1ns/1ps -work work "${INCDIRS[@]}" "${DEFINES[@]}" "${SRCS[@]}" | tee compile.log

if [ "$WAVES" = 1 ]; then
  VOPT="-voptargs=+acc"
  DO_CMD="log -r /*; run -all; quit -f"
else
  VOPT=""
  DO_CMD="run -all; quit -f"
fi

echo "=== Run"
vsim -c work.tb_top $VOPT -sv_seed "$SEED" +TEST="$TEST" -do "$DO_CMD" | tee run.log

echo "=== Logs in: $OUT"
[ "$WAVES" = 1 ] && echo "=== Waves in: $OUT/vsim.wlf"
exit 0
