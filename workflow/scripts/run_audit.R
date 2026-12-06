args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2)
source('R/data_audit.R')
audit_archive(args[1],args[2])
