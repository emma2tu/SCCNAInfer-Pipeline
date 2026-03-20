# IGVF-SCCNAInfer Pipeline

A reproducible, bash-based pipeline for preparing single-cell BAM inputs and running the [SCCNAInfer](https://github.com/compbio-mallory/SCCNAInfer) CNV caller across donors.

🔗 **Repository:** https://github.com/emma2tu/SCCNAInfer-Pipeline

---

## Overview

This pipeline provides a structured workflow to:

1. Organize single-cell BAM files by donor
2. Generate genome bins
3. Build GC/mappability reference files
4. Compute bin × cell read-depth matrices using `bedtools multicov`
5. Run SCCNAInfer per donor to infer CNVs and subclones

It is designed for **HPC environments** and supports **parallelized execution via `qsub`**.

---

## SCCNAInfer Version

This pipeline uses a fixed SCCNAInfer commit for reproducibility.

```bash
cd ./tools/SCCNAInfer
git rev-parse HEAD
```

Expected output:
aa9a689f405a6ac5f837b0034b31530b08841e3d

---

## Project Structure

```text
IGVF-sccnainfer
├── data
│   ├── bam_mc
│   ├── bins
│   ├── gcmap
│   ├── manifest
│   ├── hg38
│   └── read_depth
├── envs
├── results
├── scripts
├── tools
│   └── SCCNAInfer
├── README.md
└── environment.yml
```

---

## Requirements

- Linux / HPC environment
- `conda` or `mamba`
- `bedtools`, `samtools`
- SGE scheduler (`qsub`)
- BAM files + `.bai` indices
- hg38 reference files:
    - FASTA
    - FASTA index (`.fai`)
    - chromosome sizes file
    
---

## Quick Start

```bash
git clone https://github.com/emma2tu/SCCNAInfer-Pipeline.git
cd SCCNAInfer-Pipeline
```

---

## 1) Create Environment

```bash
module load conda
mamba env create -f environment.yml --prefix ./envs/sccnainfer
conda activate ./envs/sccnainfer
```

**What this does:**
- Installs all dependencies
- Creates a reproducible local environment

---

## 2) Clone SCCNAInfer

```bash
cd tools
git clone https://github.com/compbio-mallory/SCCNAInfer.git
cd SCCNAInfer
git checkout aa9a689f405a6ac5f837b0034b31530b08841e3d
cd ../../
```

---

## 3) Initialize Project Paths

```bash
export PROJECT=$PWD
export DATA=$PROJECT/data
export SCRIPTS=$PROJECT/scripts
export SCCNA=$PROJECT/tools/SCCNAInfer
```

---

## 4) Add Your Manifest

```bash
mkdir -p $DATA/manifest
cp /path/to/your/manifest.csv $DATA/manifest/
```

**Required columns:**
```text
cell_id,donor_id,bam_mc_path```

Example:
```text
cell_001,donor_1,/path/to/cell_001.bam
cell_002,donor_1,/path/to/cell_002.bam
```

---

## 5) Organize BAMs by Donor

```bash
chmod u+x $SCRIPTS/link_bams_by_donor.sh
$SCRIPTS/link_bams_by_donor.sh
```

**What this does:**
- Reads manifest
- Creates donor folders
- Symlinks BAMs into `data/bam_mc/`

---

## Add hg238 Reference Files

Please these into:
`data/hg38/`

Files required:
- FASTA
- `.fai`
- chromosome sizes

Then:
```bash
export REF_FA=$DATA/hg38/GCA_000001405.15_GRCh38_no_alt_analysis_set.fa
export CHR_SIZES=$DATA/hg38/chromsizes.tsv
export BIN=500000
```

---

## 7) Generate Genome Bins

```bash
mkdir -p $DATA/bins
bedtools makewindows -g $CHR_SIZES -w $BIN \
> $DATA/bins/bins_500kb_hg38.bed
```

---

## 8) Add Bin IDs

```bash
awk 'BEGIN{OFS="\t"}{print $1,$2,$3,NR}' \
$DATA/bins/bins_500kb_hg38.bed \
> $DATA/bins/bins_with_ids_500kb_hg38.bed
```

---

## 9) Download Mappability Track

```bash
mkdir -p $DATA/gcmap

wget -P $DATA/gcmap \
https://hgdownload.soe.ucsc.edu/goldenPath/hg38/encodeDCC/wgEncodeMapability/wgEncodeCrgMapabilityAlign100mer.bigWig

ln -sf $DATA/gcmap/wgEncodeCrgMapabilityAlign100mer.bigWig \
$DATA/gcmap/hg38_mappability.bigWig
```

---

## 10) Generate GC Map

```bash
export WORK=$DATA/gcmap
export FA=$REF_FA
export BINS=$DATA/bins/bins_500kb_hg38.bed

python $SCCNA/scripts/cal_gc_map.py $WORK $FA hg38 $BINS
```

**Output:**
`data/gcmap/gc_map.tsv`

---

## 11) Verify BAM Index Files

```bash
chmod u+x $SCRIPTS/check_bam_bai_counts.sh
$SCRIPTS/check_bam_bai_counts.sh
```

**Fix missing indices if needed:**
```bash
samtools index sample.bam
```

---

## 12) Prepare Multicov Inputs

```bash
chmod u+x $SCRIPTS/prepare_multicov_inputs.sh
$SCRIPTS/prepare_multicov_inputs.sh
```

**What this does:**
- Groups BAMs into chunks
- Prevents memory/file-handle issues

---

## 13) Run Multicov (Parallel)

```bash
chmod u+x $SCRIPTS/qsub_multicov_array.sh
$SCRIPTS/qsub_multicov_array.sh
```

---

## 14) Merge Multicov Inputs

```bash
chmod u+x $SCRIPTS/merge_multicov_chunks.sh
$SCRIPTS/merge_multicov_chunks.sh
```

---

## 15) Finalize Read-Depth Matrices

```bash
chmod u+x $SCRIPTS/finalize_read_depth_matrices.sh
$SCRIPTS/finalize_read_depth_matrices.sh
```

Outputs:
`data/read_depth/`
Each file = bin x cell count matrix per donor

---

## 16) Create Donor List

```bash
ls $DATA/bam_mc > $DATA/donors.list
```

---

## 17) Run SCCNAInfer

```bash
chmod u+x $SCRIPTS/qsub_sccnainfer_array.sh

N=$(wc -l < $DATA/donors.list)

qsub -t 1-$N:1 $SCRIPTS/qsub_sccnainfer_array.sh
```

---

## Outputs

```text
results/
├── donor_1_cnv/
├── donor_2_cnv/
└── ...
```

Each contains:
- CNV segmentation
- subclone assignments

---

## Full Pipeline (summary)

```bash
# setup
mamba env create -f environment.yml --prefix ./envs/sccnainfer
conda activate ./envs/sccnainfer

cd tools
git clone https://github.com/compbio-mallory/SCCNAInfer.git
cd SCCNAInfer
git checkout aa9a689f405a6ac5f837b0034b31530b08841e3d
cd ../../

export PROJECT=$PWD
export DATA=$PROJECT/data
export SCRIPTS=$PROJECT/scripts
export SCCNA=$PROJECT/tools/SCCNAInfer

# run pipeline
$SCRIPTS/link_bams_by_donor.sh
$SCRIPTS/check_bam_bai_counts.sh
$SCRIPTS/prepare_multicov_inputs.sh
$SCRIPTS/qsub_multicov_array.sh
$SCRIPTS/merge_multicov_chunks.sh
$SCRIPTS/finalize_read_depth_matrices.sh

ls $DATA/bam_mc > $DATA/donors.list
N=$(wc -l < $DATA/donors.list)

qsub -t 1-$N:1 $SCRIPTS/qsub_sccnainfer_array.sh
```

---

## Troubleshooting

**Missing `.bai` files**
```bash
samtools index file.bam
```

**Too many BAMs open**
- Reduce chunk size in `prepare_multicov_inputs.sh `

**Path issues**
Ensure:
```bash
export SCCNA=$PROJECT/tools/SCCNAInfer
```

**Manifest errors**
- Must include: `cell_id`, `donor_id`, `bam_mc_path`

---

## Citation

Please cite:
- SCCNAInfer: https://github.com/compbio-mallory/SCCNAInfer

---

## Notes

This repository is a **wrapper pipeline** for SCCNAInfer focused on:
- reproducibility
- HPC scalability
- structured preprocessing of single-cell BAM data
