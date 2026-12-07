#!/usr/bin/env bash
# Sync Rocq & Roll student .v files and slide PDFs into src/rocq-roll/
# from the canonical course repo at
# ~/Documents/Teaching/tutorials/Rocq-Roll-2027.
#
# Run from the webpage repo root: bash scripts/sync-rocq-roll.sh
# Then commit the changes in src/rocq-roll/ as usual.

set -euo pipefail

COURSE="${COURSE:-$HOME/Documents/Teaching/tutorials/Rocq-Roll-2027}"
DEST="src/rocq-roll"

if [[ ! -d "$COURSE" ]]; then
  echo "course dir not found: $COURSE" >&2
  exit 1
fi

mkdir -p "$DEST"

# Student .v files and their _RocqProject (what students download).
for f in _RocqProject basics.v formulas.v induction.v stlc.v safety.v; do
  if [[ -f "$COURSE/code-student/$f" ]]; then
    cp "$COURSE/code-student/$f" "$DEST/$f"
    echo "copied code-student/$f"
  fi
done

# Lecture slide PDFs.
for i in 1 2 3 4; do
  src="$COURSE/slides/lecture-$i.pdf"
  if [[ -f "$src" ]]; then
    cp "$src" "$DEST/lecture-$i.pdf"
    echo "copied slides/lecture-$i.pdf"
  fi
done

echo "done. review with: git -C $(pwd) status $DEST"
