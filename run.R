# Run from the repository root.
ids <- c("GSE152805","GSE169454")
args <- commandArgs(TRUE)
if(!length(args)) args <- ids
stopifnot(all(args %in% ids),rmarkdown::pandoc_available())
for(series in args){
  dest <- file.path("results",series,"v3")
  dir.create(dest,recursive=TRUE,showWarnings=FALSE)
  opts <- list(input=Sys.getenv(paste0(series,"_INPUT"),file.path("data",series)),
               reuse=Sys.getenv(paste0(series,"_CACHE"),""))
  rmarkdown::render(paste0(series,".Rmd"),params=opts,
    output_dir=normalizePath(dest),knit_root_dir=getwd(),envir=new.env(parent=globalenv()))
  gc()
}
if(setequal(args,ids)) source("validate.R")
