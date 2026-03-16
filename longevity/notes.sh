#Setting up snpArcher v2
mamba create -c conda-forge -c bioconda -n snparcher_v2 "snakemake>=9" "python==3.11.4"
mamba activate snparcher_v2

git clone https://github.com/harvardinformatics/snpArcher.git
mv snpArcher snpArcher_longevity
cd snpArcher_longevity

#Copy over sample sheet
cp /Genomics/argo/users/ed7982/crvi-analysis/longevity/config/longevity_sample_sheet.csv /scratch/tmp/ed7982/chromium/github/longevity/snpArcher_longevity/config
#rename: print col1, "fastq", col6;col7
# Step 1: Extract columns with comma separators
awk -F, '{print $1",fastq,"$6";"$7}' longevity_sample_sheet.csv > longevity_sample_sheet_v2.csv
# Step 2: Replace the header row
sed -i '1s/.*/sample_id,input_type,input/' longevity_sample_sheet_v2.csv
rm longevity_sample_sheet.csv

#Copy slurm config from acute dna
cp -r /scratch/tmp/ed7982/chromium/acute_dna/snpArcher_acute_dna/workflow-profiles/slurm /scratch/tmp/ed7982/chromium/github/longevity/snpArcher_longevity/workflow-profiles

#IMPORTANT
pip install snakemake-executor-plugin-slurm
conda activate snparcher_v2
conda install -c conda-forge "conda>=24.7.1"

snakemake --executor slurm -s /scratch/tmp/ed7982/chromium/github/longevity/snpArcher_longevity/workflow/Snakefile -d /scratch/tmp/ed7982/chromium/github/longevity/snpArcher_longevity --cores all --use-conda --workflow-profile /scratch/tmp/ed7982/chromium/github/longevity/snpArcher_longevity/workflow-profiles/slurm --rerun-incomplete