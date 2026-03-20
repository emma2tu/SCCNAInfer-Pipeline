#!/bin/bash
#$ -cwd
#$ -j y
#$ -o /u/project/cluo/emmatu/projects/IGVF-sccnainfer/logs/multicov_logs/multicov.$JOB_ID.$TASK_ID
#$ -l h_rt=24:00:00,h_data=4G
#$ -pe shared 1
#$ -t 1-102:1

set -euo pipefail

PROJECT=/u/project/cluo/emmatu/projects/IGVF-sccnainfer
DATA=$PROJECT/data
BINREF=$DATA/bins/bins_with_ids_500kb_hg38.bed
MANIFEST=$DATA/read_depth/multicov_chunks.tsv
BEDTOOLS=$PROJECT/envs/sccnainfer/bin/bedtools

line=$(sed -n "${SGE_TASK_ID}p" "$MANIFEST")
DONOR=$(echo "$line" | cut -f1)
TAG=$(echo "$line"   | cut -f2)
PART=$(echo "$line"  | cut -f3)
OUT=$(echo "$line"   | cut -f4)

mkdir -p "$(dirname "$OUT")"

echo "JOB_ID=$JOB_ID TASK_ID=$SGE_TASK_ID DONOR=$DONOR CHUNK=$TAG"
echo "Started: $(date)"
echo "Node: $(hostname)"
echo "PART=$PART"
echo "OUT=$OUT"

if [[ -f "$OUT" ]]; then
  echo "Output already exists, skipping."
  exit 0
fi

/usr/bin/time -v xargs -a "$PART" "$BEDTOOLS" multicov -bed "$BINREF" -bams > "$OUT"

echo "Finished: $(date)"