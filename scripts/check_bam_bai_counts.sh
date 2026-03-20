#!/usr/bin/env bash
# Check that each donor has a matching number of BAM and BAI files

BAM_ROOT="$PROJECT/data/bam_mc"

printf "%-15s %8s %8s %8s\n" "DONOR" "BAMs" "BAIs" "OK?"
echo "----------------------------------------------------"

for donor_dir in "$BAM_ROOT"/*; do
  [[ -d "$donor_dir" ]] || continue

  donor=$(basename "$donor_dir")

  n_bam=$(ls "$donor_dir"/*.bam 2>/dev/null | wc -l)
  n_bai=$(ls "$donor_dir"/*.bam.bai 2>/dev/null | wc -l)

  if [[ "$n_bam" -eq "$n_bai" ]]; then
    status="YES"
  else
    status="NO"
  fi

  printf "%-15s %8d %8d %8s\n" "$donor" "$n_bam" "$n_bai" "$status"
done


### RUN THE FOLLOWING CODE TO LIST EXACTLY WHICH BAMS ARE MISSING BAIS
# for donor_dir in "$PROJECT/data/bam_mc"/*; do
#   [[ -d "$donor_dir" ]] || continue
#   echo "Checking $(basename "$donor_dir")"
#   for bam in "$donor_dir"/*.bam; do
#     [[ -f "$bam.bai" ]] || echo "  MISSING BAI: $bam"
#   done
# done