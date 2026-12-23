# Reference files are used only after rendering.
ids <- c("GSE152805","GSE169454")
load_both <- function(name,cols){
  do.call(rbind,lapply(ids,function(id){
    d <- read.csv(file.path("results",id,"v3",name),stringsAsFactors=FALSE)
    d$series <- id
    d[,c("series",cols),drop=FALSE]
  }))
}
qc <- load_both("Table3d.csv",c("gsm","sample","donor","group","deposited","before","after_QC","doublets","QC_failed","singlets","doublet_pct","retained_pct"))
expr <- load_both("04_sample_endpoints.csv",c("gsm","sample","donor","group","n","median_UMI","mean_expr","positive","pct_positive"))
tests <- load_both("04_tests.csv",c("endpoint","contrast","method","n1","n2","effect","p","BH_final"))
stopifnot(nrow(expr)==13,nrow(qc)==13,nrow(tests)==4,!anyDuplicated(expr$gsm),
          !anyDuplicated(qc$gsm),all(expr$n==qc$singlets[match(expr$gsm,qc$gsm)]))
write.csv(qc,"results/Table3d.csv",row.names=FALSE)
write.csv(expr,"results/Table3e.csv",row.names=FALSE)
write.csv(tests,"results/Table3f.csv",row.names=FALSE)
compare <- function(ref,obs,key,fields){
  i <- match(key(ref),key(obs))
  stopifnot(!anyNA(i),!anyDuplicated(key(obs)))
  do.call(rbind,lapply(fields,function(k){
    delta <- obs[[k]][i]-ref[[k]]
    data.frame(key=key(ref),metric=k,expected=ref[[k]],observed=obs[[k]][i],
               pass=is.finite(delta) & abs(delta)<1e-7)
  }))
}
ref <- read.csv("reference/samples.csv")
qc$input <- qc$before
qc$pass <- qc$after_QC
key <- function(x) paste(x$series,x$gsm)
res <- rbind(compare(ref,qc,key,c("input","pass","doublets","singlets")),
  compare(ref,expr,key,c("median_UMI","mean_expr","positive","pct_positive")),
  compare(read.csv("reference/tests.csv"),tests,function(x) paste(x$series,x$endpoint),c("effect","p","BH_final")))
write.csv(res,"results/validation.csv",row.names=FALSE)
if(!all(res$pass)) stop("Differences from Supplementary Table 3. Inspect results/validation.csv and package versions.")
message("All reference checks passed.")
