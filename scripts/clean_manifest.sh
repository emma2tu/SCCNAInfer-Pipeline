#!/usr/bin/env bash
# Keep only: wellprefix -> cell_id, line -> donor_id, bam_mc_path

awk -F',' 'BEGIN{OFS=","}
NR==1 {print "cell_id","donor_id","bam_mc_path"; next}
{print $2,$3,$7}
' ./data/manifest/combined_manifest.csv \
> ./data/manifest/manifest.csv

## TO RUN IN TERMINAL ##
# chmod +x ./scripts/clean_manifest.sh
# ./scripts/clean_manifest.sh