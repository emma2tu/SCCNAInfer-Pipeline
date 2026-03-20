#!/usr/bin/env bash
set -euo pipefail

OUT_ROOT="$DATA/read_depth"
MANIFEST="$OUT_ROOT/multicov_chunks.tsv"

: > "$MANIFEST"

for OUT in "$OUT_ROOT"/*; do
  [[ -d "$OUT" ]] || continue
  DONOR=$(basename "$OUT")
  BAM_CHUNKS="$OUT/_chunks/bam_lists"
  COV_CHUNKS="$OUT/_chunks/cov_outputs"
  mkdir -p "$COV_CHUNKS"

  for part in "$BAM_CHUNKS"/bams.part.*; do
    [[ -f "$part" ]] || continue
    tag=$(basename "$part" | sed 's/bams.part.//')
    chunk_out="$COV_CHUNKS/cov.chunk.$tag.tsv"
    printf "%s\t%s\t%s\t%s\n" "$DONOR" "$tag" "$part" "$chunk_out" >> "$MANIFEST"
  done
done

echo "Wrote $MANIFEST"
wc -l "$MANIFEST"

## TO RUN IN TERMINAL ##
# chmod +x ./scripts/make_multicov_chunk_manifest.sh
# ./scripts/make_multicov_chunk_manifest.sh