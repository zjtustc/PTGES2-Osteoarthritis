# PTGES2 expression in human cartilage

Two independent single-cell reanalyses of public human cartilage datasets. Each notebook runs from count matrices to a rendered HTML report, specimen-level estimates and figures.

| Notebook | Study design | Outputs |
|---|---|---|
| GSE152805.Rmd | Chou et al. (2020), three OA donors with paired oLT and MT specimens | Fig. 1c,d (PTGES2), Supplementary Fig. 1c (PTGES) |
| GSE169454.Rmd | Fu et al. (2021), three normal and four OA donors | Supplementary Fig. 1a (condition and PTGES2 overlay), 1b (donor summaries) |
| validate.R | Both studies | Supplementary Table 3d (QC), 3e (PTGES2), 3f (tests) |

The notebooks do not include Monocle3 trajectories, bulk sequencing or animal experiments. Supplementary Fig. 1a is regenerated on the post-Harmony embedding. Confirm panel layout against the submitted artwork.

## Inputs

Download the supplementary 10x matrices from [GSE152805](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE152805) and [GSE169454](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE169454). Use one directory per series.

* Extract GSE152805 into data/GSE152805. Keep GSM prefixes or use subfolders OA_oLT_113, OA_oLT_116, OA_oLT_118, OA_MT_113, OA_MT_116 and OA_MT_118. Synovial samples are excluded.
* Place GSE169454_RAW.tar in data/GSE169454, or provide its extracted files. Use filtered matrices and retain GSM prefixes or sample names normal1 through normal3 and oa1 through oa4.
* Each matrix.mtx, barcodes.tsv and features.tsv (or genes.tsv) triplet must share a prefix and directory. Plain and gzip-compressed files are supported. Feature names must contain human symbols. Verify barcode counts against the notebook manifest.

## Run

Use R >= 4.3, Seurat 5, Harmony 1.x and Pandoc. From the repository root:

```bash
Rscript install.R
Rscript run.R
```

Run one series with e.g. `Rscript run.R GSE152805`. Run `Rscript validate.R` after both individual reports complete. Point GSE152805_INPUT and GSE169454_INPUT to existing data directories if needed. Optional GSE152805_CACHE and GSE169454_CACHE each accept a directory containing matching 01_audit.rds and 02_integrated.rds from the same v3 analysis. Leave these unset to recompute QC and integration. Cache mode skips those computations. Start with clean results directories to avoid mixing runs.

## Interpretation and checks

Each specimen is processed as one capture. Retain 200 < genes < 5000, at least 1000 UMIs, mitochondrial fraction <10%, hemoglobin fraction <5% and log10(genes)/log10(UMIs) >=0.7. Run scDblFinder independently after QC. Use donor-adjusted Harmony coordinates for visualization and exploratory clustering only. Cartilage marker plots are descriptive. No cluster labels or positivity thresholds select the cells for inference.

The mean includes zeros in the log-normalized RNA layer. Positivity requires at least one raw UMI. Each specimen contributes one value per endpoint. Two-sided Wilcoxon signed-rank tests use matched donors for MT vs oLT. Rank-sum tests use independent donors for OA vs normal. Effects are median paired differences or differences in group medians, respectively. Positive-cell differences are in percentage points. BH adjustment is applied to the two endpoints per gene within each study.

Outputs are written to results/<series>/v3. The combined CSVs and validation.csv are in results/. The reference directory contains aggregate values transcribed programmatically from Supplementary Table 3d–f. These are validation targets only. Expected singlets are 23,350 and 52,708, respectively. Both PTGES2 endpoints have adjusted P = 0.25 in GSE152805 and 0.40 in GSE169454. No reference values were available for PTGES. The original package environment was not locked. Inspect sessionInfo.txt and 00_versions.csv if doublet calls or embeddings differ. Do not overwrite results with reference values.
