source('R/preprocessing.R')
a <- commandArgs(TRUE); stopifnot(length(a)==3L)
preprocess(a[1],a[2],a[3])
