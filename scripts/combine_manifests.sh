#!/usr/bin/env bash
# Combine all CSV manifests in ./data/manifest into one file (keep only one header)

awk 'FNR==1 && NR!=1 {next} {print}' ./data/manifest/*.csv \
> ./data/manifest/combined_manifest.csv

## TO RUN IN TERMINAL ##
# chmod +x ./scripts/combine_manifests.sh
# ./scripts/combine_manifests.sh