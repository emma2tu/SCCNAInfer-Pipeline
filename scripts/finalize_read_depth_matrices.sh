#!/usr/bin/env bash
set -euo pipefail

OUT_ROOT="$DATA/read_depth"

for OUT in "$OUT_ROOT"/*; do
  [[ -d "$OUT" ]] || continue

  DONOR=$(basename "$OUT")
  IN="$OUT/cov.merged.tsv"
  BAMS="$OUT/bams.list"
  OUTFILE="$OUT/cov.final.tsv"

  echo "Finalizing matrix for $DONOR ..."

  [[ -f "$IN" ]] || { echo "  Missing $IN, skipping"; continue; }
  [[ -f "$BAMS" ]] || { echo "  Missing $BAMS, skipping"; continue; }

  {
    # Header: CHROM START END + cell IDs from bams.list
    awk '
      BEGIN { OFS="\t" }
      {
        gsub(/^.*\//, "", $0)   # remove path
        gsub(/\.bam$/, "", $0)  # remove .bam
        cells[++n] = $0
      }
      END {
        printf "CHROM\tSTART\tEND"
        for (i = 1; i <= n; i++) {
          printf "\t%s", cells[i]
        }
        printf "\n"
      }
    ' "$BAMS"

    # Data: keep cols 1,2,3 and 5..NF (drop BIN_ID col 4)
    awk '
      BEGIN { OFS="\t" }
      {
        printf "%s\t%s\t%s", $1, $2, $3
        for (i = 5; i <= NF; i++) {
          printf "\t%s", $i
        }
        printf "\n"
      }
    ' "$IN"
  } > "$OUTFILE"

  echo "  Wrote: $OUTFILE"

  # QC checks
  in_lines=$(wc -l < "$IN")
  out_lines=$(wc -l < "$OUTFILE")
  bam_count=$(wc -l < "$BAMS")
  out_cols=$(awk -F'\t' 'NR==1{print NF; exit}' "$OUTFILE")

  echo "  Input rows:   $in_lines"
  echo "  Output lines: $out_lines"
  echo "  Expected output lines: $((in_lines + 1))"
  echo "  BAMs:         $bam_count"
  echo "  Output cols:  $out_cols"
  echo "  Expected cols: $((bam_count + 3))"

  if [[ "$out_lines" -ne $((in_lines + 1)) ]]; then
    echo "  ERROR: line count mismatch in $OUTFILE" >&2
    exit 1
  fi

  if [[ "$out_cols" -ne $((bam_count + 3)) ]]; then
    echo "  ERROR: column count mismatch in $OUTFILE" >&2
    exit 1
  fi

  echo
done