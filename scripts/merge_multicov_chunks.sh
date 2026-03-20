#!/usr/bin/env bash
set -euo pipefail

OUT_ROOT="$DATA/read_depth"

for OUT in "$OUT_ROOT"/*; do
  [[ -d "$OUT" ]] || continue

  DONOR=$(basename "$OUT")
  COV_CHUNKS="$OUT/_chunks/cov_outputs"
  MERGED="$OUT/cov.merged.tsv"
  TMP="$OUT/cov.merged.tmp.tsv"

  echo "Merging chunks for $DONOR ..."

  first=$(ls "$COV_CHUNKS"/cov.chunk.*.tsv 2>/dev/null | sort | head -n 1)

  if [[ -z "${first:-}" ]]; then
    echo "  No chunk outputs found, skipping"
    continue
  fi

  cp "$first" "$MERGED"

  for f in $(ls "$COV_CHUNKS"/cov.chunk.*.tsv | sort); do
    [[ "$f" == "$first" ]] && continue
    paste "$MERGED" <(cut -f5- "$f") > "$TMP"
    mv "$TMP" "$MERGED"
  done

  echo "  Wrote: $MERGED"
  awk -F'\t' 'NR==1{print "  merged cols:", NF; exit}' "$MERGED"
done