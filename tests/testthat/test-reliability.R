source(testthat::test_path("..", "..", "R", "reliability.R"), local = TRUE)
testthat::test_that('duration factors agree with covariance matrix identities',{
 for(r in c(-.8,0,.8)) for(d in 1:9) testthat::expect_equal(variance_factor(d,r),mean(r^abs(outer(seq_len(d),seq_len(d),'-'))))
 for(d in 1:9) testthat::expect_equal(variance_factor(d,0),1/d)
 testthat::expect_equal(reliability(2,3,1),.4)
 testthat::expect_true(is.na(reliability(0,0,1)))
})
