#!/usr/bin/env bash
set -euo pipefail

BAM_ROOT="$DATA/bam_mc"
OUT_ROOT="$DATA/read_depth"
CHUNK=50

mkdir -p "$OUT_ROOT"

for BAMD in "$BAM_ROOT"/*; do
  [[ -d "$BAMD" ]] || continue

  DONOR=$(basename "$BAMD")
  OUT="$OUT_ROOT/$DONOR"
  CHUNK_ROOT="$OUT/_chunks"
  BAM_CHUNKS="$CHUNK_ROOT/bam_lists"

  mkdir -p "$OUT"
  mkdir -p "$BAM_CHUNKS"

  echo "Preparing $DONOR ..."

  printf '%s\n' "$BAMD"/*.bam | sort > "$OUT/bams.list"

  n_bams=$(wc -l < "$OUT/bams.list")
  echo "  Found BAMs: $n_bams"

  rm -f "$BAM_CHUNKS"/bams.part.*
  split -l "$CHUNK" -d -a 3 "$OUT/bams.list" "$BAM_CHUNKS/bams.part."

  echo "  BAMs:   $n_bams"
  echo "  Chunks: $(find "$BAM_CHUNKS" -maxdepth 1 -name 'bams.part.*' | wc -l)"
done

## TO RUN IN TERMINAL ##
# chmod +x ./scripts/prepare_multicov_inputs.sh
# ./scripts/prepare_multicov_inputs.sh