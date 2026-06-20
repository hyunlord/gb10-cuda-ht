#!/usr/bin/env bash
# profile.sh — wrap `ncu --set full` and save a timestamped report.
#
# Usage:
#   bench/profile.sh <binary> [output_dir] [-- <args passed to binary>]
#
# Examples:
#   bench/profile.sh 01-fundamentals/vecadd
#   bench/profile.sh 01-fundamentals/vecadd writeups/ncu
#   bench/profile.sh 01-fundamentals/vecadd -- 1048576
#
# Default output dir : <repo>/01-fundamentals/ncu-logs/
# Report file name   : <binary-basename>_<UTC-timestamp>.ncu-rep
#
# Note: `ncu --set full` may require profiling permissions. If you hit
# ERR_NVGPUCTRPERM, run via sudo or enable counters for non-admin users.

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "usage: $0 <binary> [output_dir] [-- <program args>]" >&2
    exit 1
fi

# Resolve the repo root from this script's location so the default output
# dir works no matter where the script is invoked from.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

BIN="$1"; shift

# Optional output dir: the next arg, unless it is the '--' passthrough.
OUTDIR="$REPO_ROOT/01-fundamentals/ncu-logs"
if [[ $# -gt 0 && "$1" != "--" ]]; then
    OUTDIR="$1"; shift
fi

# Drop the optional '--' separator; anything after it goes to the binary.
if [[ $# -gt 0 && "$1" == "--" ]]; then
    shift
fi

if [[ ! -x "$BIN" ]]; then
    echo "error: '$BIN' is not an executable file" >&2
    exit 1
fi

mkdir -p "$OUTDIR"

STAMP="$(date -u +%Y%m%d-%H%M%S)"
NAME="$(basename "$BIN")"
OUT="$OUTDIR/${NAME}_${STAMP}"   # ncu appends the .ncu-rep extension

echo ">> profiling '$BIN'  ->  ${OUT}.ncu-rep" >&2
ncu --set full --force-overwrite --export "$OUT" "$BIN" "$@"
