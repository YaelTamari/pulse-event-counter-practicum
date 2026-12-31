#!/usr/bin/env bash
# Basic run script (Questa): compiles files.f plus one test, then runs it.
#
# Usage:   bash sim/run.sh <test_name> [waves] [seed=<n>]
# Example: bash sim/run.sh threshold_basic
#          bash sim/run.sh threshold_basic waves seed=7
#
# The test is the file tests/<test_name>.sv.
# Works from the repo root, from sim/, and on EDA Playground,
# where all files sit in one folder without sub-folders.

set -eo pipefail

TEST="$1"
if [ -z "$TEST" ]; then
  echo "Usage: bash sim/run.sh <test_name> [waves] [seed=<n>]"
  exit 1
fi

WAVES=0
SEED=1
for arg in "${@:2}"; do
  case "$arg" in
    waves)  WAVES=1 ;;
    seed=*) SEED="${arg#seed=}" ;;
    *) echo "Unknown option: $arg"; exit 1 ;;
  esac
done

# Find the repo root (one level above this script), or stay in place on EDA Playground
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$SCRIPT_DIR/../rtl" ]; then
  ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
else
  ROOT="$SCRIPT_DIR"
fi
FILELIST="$SCRIPT_DIR/files.f"

# Use a path as written if it exists; otherwise look for the bare file name (EDA Playground)
resolve() {
  if   [ -f "$ROOT/$1" ];          then echo "$ROOT/$1"
  elif [ -f "$ROOT/$(basename "$1")" ]; then echo "$ROOT/$(basename "$1")"
  else echo "File not found: $1" >&2; return 1
  fi
}

SRCS=()
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"                       # tolerate Windows line endings
  line="$(echo "$line" | sed 's#//.*##' | xargs)"
  [ -z "$line" ] && continue
  SRCS+=("$(resolve "$line")")
done < "$FILELIST"
SRCS+=("$(resolve "tests/$TEST.sv")")

OUT="$ROOT/sim/out/$TEST"
[ -d "$ROOT/sim" ] || OUT="$ROOT/out/$TEST"
mkdir -p "$OUT"
cd "$OUT"

echo "=== Compile: ${#SRCS[@]} files, test=$TEST, seed=$SEED, waves=$WAVES"
vlib work
vlog -sv -work work "${SRCS[@]}" | tee compile.log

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