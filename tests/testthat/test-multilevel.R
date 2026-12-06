source(testthat::test_path('../../R/multilevel.R'))
testthat::test_that('actual Phase 4 coordinates satisfy basic REML invariants', {
 p<-testthat::test_path('../../results/smoothing/coordinates.csv'); if(!file.exists(p)) stop('Phase 4 results required')
 x<-read.csv(p); x<-subset(x,device=='Libre GL' & basis=='spline' & coordinate==1); g<-make_groups(x$subject,x$date); f<-fit_coordinate(x$value,g,0); testthat::expect_true(all(is.finite(f))); testthat::expect_true(all(f[1:2]>=0)); testthat::expect_equal(unname(fit_coordinate(x$value+10,g,0)[1:2]),unname(f[1:2]),tolerance=1e-5)
})
