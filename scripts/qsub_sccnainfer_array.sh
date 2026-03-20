#!/bin/bash
#$ -cwd
#$ -j y
#$ -o /u/project/cluo/emmatu/projects/IGVF-sccnainfer/logs/sccnainfer_logs/sccnainfer.$JOB_ID.$TASK_ID
#$ -l h_rt=24:00:00,h_data=8G
#$ -pe shared 1

set -euo pipefail

PROJECT=/u/project/cluo/emmatu/projects/IGVF-sccnainfer
DATA=$PROJECT/data
RESULTS=$PROJECT/results
SCCNA=$PROJECT/tools/SCCNAInfer
PYTHON_BIN=$PROJECT/envs/sccnainfer/bin/python

MANIFEST=$DATA/donors.list
GC=$DATA/gcmap/gc_map.tsv
SCRIPT=$SCCNA/scripts/SCCNAInfer_main.py

echo "JOB_ID=$JOB_ID"
echo "TASK_ID=$SGE_TASK_ID"
echo "HOSTNAME=$(hostname)"
echo "START=$(date)"

[[ -f "$MANIFEST" ]] || { echo "ERROR: Missing donor manifest: $MANIFEST" >&2; exit 1; }
[[ -f "$GC" ]] || { echo "ERROR: Missing GC map: $GC" >&2; exit 1; }
[[ -f "$SCRIPT" ]] || { echo "ERROR: Missing SCCNAInfer_main.py: $SCRIPT" >&2; exit 1; }
[[ -x "$PYTHON_BIN" ]] || { echo "ERROR: Missing python executable: $PYTHON_BIN" >&2; exit 1; }

DONOR=$(sed -n "${SGE_TASK_ID}p" "$MANIFEST")

[[ -n "${DONOR:-}" ]] || { echo "ERROR: No donor found for task $SGE_TASK_ID" >&2; exit 1; }

READS=$DATA/read_depth/$DONOR/cov.final.tsv
OUTDIR=$RESULTS/$DONOR

echo "DONOR=$DONOR"
echo "READS=$READS"
echo "GC=$GC"
echo "OUTDIR=$OUTDIR"

[[ -f "$READS" ]] || { echo "ERROR: Missing reads matrix for $DONOR: $READS" >&2; exit 1; }

mkdir -p "$OUTDIR"

# Optional skip if output already looks complete enough
# Change/remove this if SCCNAInfer uses a different key output file you prefer to check
if [[ -e "$OUTDIR/${DONOR}"* ]]; then
  echo "NOTICE: Existing SCCNAInfer outputs detected in $OUTDIR"
fi

/usr/bin/time -v "$PYTHON_BIN" "$SCRIPT" \
  -cov "$READS" \
  -path "$OUTDIR" \
  -gc "$GC" \
  -out "$DONOR" \
  -ref hg38

echo "END=$(date)"
echo "DONE: $DONOR"