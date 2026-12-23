cran <- c("BiocManager","Seurat","SeuratObject","harmony","Matrix","ggplot2",
          "patchwork","knitr","rmarkdown","dplyr","tidyr","scales")
bioc <- c("SingleCellExperiment","scDblFinder","BiocParallel")
missing <- function(pkgs) setdiff(pkgs,rownames(installed.packages()))
if(length(missing(cran))) install.packages(missing(cran),repos="https://cloud.r-project.org")
if(length(missing(bioc))) BiocManager::install(missing(bioc),ask=FALSE,update=FALSE)
