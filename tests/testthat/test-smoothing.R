root <- Sys.getenv('CGM_PROJECT_ROOT',unset=getwd())
testthat::test_that('observed curves have finite representations and preserved source masks', {
  p <- file.path(root,'results/smoothing'); testthat::skip_if_not(file.exists(file.path(p,'fitted.csv')))
  f <- read.csv(file.path(p,'fitted.csv')); g <- read.csv(file.path(root,'results/preprocessing/trajectories.csv')); c <- read.csv(file.path(root,'results/preprocessing/cohort.csv'))
  key <- function(z) paste(z$subject,z$device,z$date,z$minute)
  ix <- match(key(f),key(g)); testthat::expect_false(anyNA(ix)); testthat::expect_equal(f$glucose,g$glucose[ix]); testthat::expect_equal(f$observed,g$observed[ix]); testthat::expect_true(all(is.finite(f$fitted)))
  eligible <- g[paste(g$subject,g$device)%in%paste(c$subject[c$included],c$device[c$included]),]
  testthat::expect_equal(nrow(f),2*nrow(eligible)); testthat::expect_false(anyDuplicated(paste(key(f),f$basis))>0)
  s <- read.csv(file.path(p,'selected.csv')); testthat::expect_equal(nrow(s),4L); testthat::expect_true(all(is.finite(s$cv_rmse)))
  for(b in list.files(p,pattern='^basis_',full.names=TRUE)) { Q <- as.matrix(read.csv(b)[,-1]); testthat::expect_equal(unname(crossprod(Q)),diag(ncol(Q)),tolerance=1e-8,ignore_attr=TRUE) }
})

testthat::test_that('expanded candidate search is complete and numerically admissible', {
  p <- file.path(root,'results/smoothing'); testthat::skip_if_not(file.exists(file.path(p,'scores.csv')))
  a <- read.csv(file.path(p,'scores.csv')); b <- read.csv(file.path(p,'selected.csv'))
  testthat::expect_equal(nrow(a),264L)
  testthat::expect_true(all(is.finite(a$min_rcond) & a$min_rcond>1e-12))
  testthat::expect_true(all(is.finite(a$mean_abs_peak_error)))
  for(i in seq_len(nrow(b))) {
    x <- a[a$device==b$device[i] & a$basis==b$basis[i],]
    testthat::expect_equal(nrow(x),66L)
    testthat::expect_equal(b$cv_rmse[i],min(x$cv_rmse))
  }
})
