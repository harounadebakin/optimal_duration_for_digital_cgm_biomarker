testthat::test_that('duration factor agrees with direct covariance summation',{
 for(r in c(-.3,0,.1,.8)) for(D in 1:9){h<-seq_len(D-1); a<-(D+2*sum((D-h)*r^h))/D^2; testthat::expect_equal(a,mean(r^abs(outer(1:D,1:D,'-'))),tolerance=1e-12)}
})
testthat::test_that('atomic checkpoint round trip',{
 source(file.path(Sys.getenv('CGM_PROJECT_ROOT'),'R/phase8.R'),local=TRUE); p<-tempfile(); on.exit(unlink(p)); atomic_rds(list(id=1L),p); testthat::expect_identical(readRDS(p),list(id=1L))
})
