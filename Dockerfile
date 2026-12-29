FROM mambaorg/micromamba:2.0.8
# Set user to root for installation (needed to avoid permission issues)
USER root
# Set working directory
WORKDIR /app

# All tools except samtools go into one environment. One install command means that the
# solver sees all of them together.
#
# The versions are fixed. Without them every rebuild moves every tool, and the results
# of two runs could differ only because the image is newer. To move a tool, change its
# version here, run the tests of the workflow, and compare versions.txt.
# The versions of python, openjdk and r-base are fixed because the Python tools, picard and
# qualimap run on them.
RUN micromamba install -y -n base -c conda-forge -c bioconda \
    bowtie2==2.5.4 \
    subread==2.1.1 \
    fastp==1.1.0 \
    fastqc==0.12.1 \
    multiqc==1.33 \
    rseqc==5.0.4 \
    bcftools==1.23 \
    deeptools==3.5.6 \
    bedtools==2.31.1 \
    picard==3.4.0 \
    bwa-mem2==2.3 \
    sra-tools==3.2.1 \
    fastq-screen==0.16.0 \
    kraken==1.1.1 \
    qualimap==2.3 \
    minimap2==2.30 \
    gffread==0.12.7 \
    wget==1.25.0 \
    pandas==2.3.3 \
    numpy==2.4.2 \
    pysam==0.23.3 \
    biopython==1.88 \
    python=3.12 \
    openjdk=24.0.2 \
    r-base=4.3.3 \
    snakemake==9.27.2 && \
    micromamba clean --all --yes

# samtools checksum gave wrong sums for the mate fields (option --check-mate) before
# samtools 1.24. Version 1.24 gives the correct sums but labels them with the old version
# number 1.0. Version 1.25 also corrects the label. The CRAM checks of the workflow use
# these sums, so do not go below 1.25.
#
# samtools has its own environment because samtools 1.25 and fastp 1.1.0 need different
# versions of the library libdeflate on arm64.
RUN micromamba create -y -p /opt/samtools -c conda-forge -c bioconda \
    samtools==1.25 && \
    micromamba clean --all --yes

# Link the tools into /usr/local/bin, which is on the standard PATH. From the samtools
# environment only the programs of the samtools package are linked, so its copies of
# shared programs such as perl do not hide those of the first environment.
RUN mkdir -p /usr/local/bin && \
    ln -s /opt/conda/bin/* /usr/local/bin/ && \
    grep -ho '"bin/[^"]*"' /opt/samtools/conda-meta/samtools-*.json | tr -d '"' | sort -u | \
    while read -r program; do ln -s "/opt/samtools/$program" /usr/local/bin/ || exit 1; done && \
    samtools --version | grep -qx 'samtools 1.25'

# Add labels for documentation
LABEL description="RNA-seq analysis container with bioinformatics tools"
LABEL tools="bowtie2, samtools, fastp, fastqc, snakemake and more"
LABEL usage="Designed for use with Snakemake and Singularity"

# Set bash shell as the default shell
SHELL ["/bin/bash", "-c"]

# For now, let's use a direct CMD without an ENTRYPOINT
CMD ["bash"]
