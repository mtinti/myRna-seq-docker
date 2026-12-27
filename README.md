# RNA-seq Docker Container

This repository contains the Dockerfile for `mtinti/rna_seq`, a comprehensive Docker container for RNA-seq data analysis that powers the [myRNA-seq Snakemake pipeline](https://github.com/mtinti/myRna-seq).

## Overview

The `mtinti/rna_seq` container bundles essential tools for RNA-seq analysis into a single, ready-to-use environment. This container eliminates the need to install and configure multiple bioinformatics tools individually, providing a consistent and reproducible environment for RNA-seq data processing.

## Included Tools

The versions are fixed in the `Dockerfile`. `versions.txt` lists every package of the image with its version, for both platforms.

Tools that the pipeline uses:

- **Snakemake**: Runs the pipeline
- **fastp**: Fast all-in-one preprocessing for FASTQ files
- **bowtie2**: Fast and sensitive read alignment
- **minimap2**: Alignment of nanopore reads
- **samtools**: Utilities for manipulating alignments in SAM/BAM/CRAM format
- **Picard**: Tools for manipulating high-throughput sequencing data
- **deepTools**: Coverage tracks
- **featureCounts** (package `subread`): Read count quantification for RNA-seq
- **Qualimap**: Quality control of alignment sequencing data
- **MultiQC**: Aggregate analysis reports across many samples
- **gffread**: Converts GFF annotations to GTF
- **SRA Toolkit**: Downloads reads from the Sequence Read Archive
- **wget**: Downloads files
- **pandas** and **NumPy**: Tables and numbers in Python

Further tools in the image: FastQC, RSeQC, BCFtools, BEDTools, bwa-mem2, FastQ Screen, Kraken, pysam (reads and writes SAM/BAM/CRAM files in Python) and Biopython.

samtools has its own environment in `/opt/samtools`. All other tools are in `/opt/conda`. The programs of both are linked into `/usr/local/bin`, so you call them by name. The image needs samtools 1.25 or newer, because `samtools checksum` gave wrong sums for the mate fields before version 1.24, and version 1.24 labels its sums with the wrong version number.

## Usage

### Pull from Docker Hub

```bash
docker pull mtinti/rna_seq:latest
```

Each image also has a tag with its date. Use a dated tag when a project must keep the same tools:

```bash
docker pull mtinti/rna_seq:2026-12-27
```

| Tag | Image |
|-----|-------|
| `2026-12-27` | samtools 1.25, Snakemake 9.27.2 |
| `2026-02-06` | samtools 1.23, Snakemake 9.16.3 |
| `latest` | The image of 2026-02-06, until a maintainer moves the tag (see below) |

Both images run on `linux/amd64` and `linux/arm64`.

### Create a Singularity/Apptainer Image

For HPC environments using Singularity/Apptainer:

```bash
singularity pull rna_seq.sif docker://mtinti/rna_seq:latest
```

To get a dated image, put its tag in the place of `latest`.

### Use with myRNA-seq Pipeline

This container is designed to work seamlessly with the [myRNA-seq Snakemake pipeline](https://github.com/mtinti/myRna-seq):

```bash
# Clone the pipeline repository
git clone https://github.com/mtinti/myRna-seq.git
cd myRna-seq

# Run the pipeline with the container
snakemake --use-singularity \
  --config singularity_image=/path/to/rna_seq.sif \
  --cores 8
```

## Building the Container

To build the container from this repository for your own computer:

```bash
git clone https://github.com/mtinti/myRna-seq-docker.git
cd myRna-seq-docker
docker build -t rna_seq:local .
```

## Maintainer workflow: publish a new image

1. Change the versions in the `Dockerfile`.
2. Build the image and run the tests of the pipeline with it.
3. Write the versions of the new image to `versions.txt` and compare them with the last commit. These commands print them:

   ```bash
   docker run --rm rna_seq:local micromamba list -p /opt/conda
   docker run --rm rna_seq:local micromamba list -p /opt/samtools
   ```

4. Push the image for both platforms with a tag that holds the date:

   ```bash
   docker login
   docker buildx build --platform linux/amd64,linux/arm64 --provenance=false \
     -t mtinti/rna_seq:2026-12-27 --push .
   ```

5. After the review, move `latest` to the dated image. This command changes only the tag and builds nothing:

   ```bash
   docker buildx imagetools create -t mtinti/rna_seq:latest mtinti/rna_seq:2026-12-27
   ```

6. Update the table of tags in this README.

Until step 5 is done for the image of 2026-12-27, `latest` still names the image of 2026-02-06. The same command with `2026-02-06` as the last tag brings the older image back.
