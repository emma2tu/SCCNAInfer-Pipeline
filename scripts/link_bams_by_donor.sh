#!/usr/bin/env bash
# Create ./data/bam_mc/<donor_id>/ and symlink each cell's BAM + BAI into it.

IN=./data/manifest/manifest.csv
OUTDIR=./data/bam_mc

mkdir -p "$OUTDIR"

# Skip header, read CSV rows
tail -n +2 "$IN" | while IFS=, read -r cell_id donor_id bam; do
  donor_dir="$OUTDIR/$donor_id"
  mkdir -p "$donor_dir"

  # Skip if BAM missing
  if [[ ! -f "$bam" ]]; then
    echo "WARNING: BAM missing: $bam" >&2
    continue
  fi

  # Symlink BAM as <cell_id>.bam
  ln -sf "$bam" "$donor_dir/${cell_id}.bam"

  # Find the corresponding BAI (either <bam>.bai or <bam without .bam>.bai)
  if [[ -f "${bam}.bai" ]]; then
    ln -sf "${bam}.bai" "$donor_dir/${cell_id}.bam.bai"
  elif [[ -f "${bam%.bam}.bai" ]]; then
    ln -sf "${bam%.bam}.bai" "$donor_dir/${cell_id}.bai"
  else
    echo "WARNING: no BAI found for $bam" >&2
  fi
done

## TO RUN IN TERMINAL ##
# chmod +x ./scripts/link_bams_by_donor.sh
# ./scripts/link_bams_by_donor.sh