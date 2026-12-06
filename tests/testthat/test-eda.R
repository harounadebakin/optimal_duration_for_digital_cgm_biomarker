testthat::test_that('empirical functional summaries preserve grid and covariance identities',{
  root <- Sys.getenv('CGM_PROJECT_ROOT',unset=getwd()); p <- file.path(root,'results/eda'); testthat::skip_if_not(dir.exists(p))
  s <- read.csv(file.path(p,'summary.csv')); f <- read.csv(file.path(p,'profile.csv')); e <- read.csv(file.path(p,'eigenvalues.csv')); c <- read.csv(file.path(p,'surface.csv'))
  testthat::expect_equal(nrow(s),4L); testthat::expect_true(all(s$participants==42)); testthat::expect_equal(sort(s$days),c(378L,378L,408L,408L)); testthat::expect_true(all(abs(s$mean_glucose[s$representation=='shape'])<1e-9))
  for(i in seq_len(nrow(s))){ a <- s[i,]; z <- f[f$device==a$device & f$representation==a$representation,]; testthat::expect_equal(nrow(z),96L); testthat::expect_equal(mean(z$within_sd^2),a$within_variance); testthat::expect_equal(mean(z$between_sd^2),a$between_mean_variance)
    for(l in unique(c$level)){ q <- c[c$device==a$device & c$representation==a$representation & c$level==l,]; C <- matrix(q$covariance,96); testthat::expect_equal(C,t(C),tolerance=1e-8); v <- e[e$device==a$device & e$representation==a$representation & e$level==l,]; testthat::expect_true(min(v$eigenvalue)> -1e-8); testthat::expect_equal(sum(v$eigenvalue),mean(diag(C)),tolerance=1e-8) }
  }
  figs <- list.files(file.path(root,'results/figures/phase5')); testthat::expect_equal(sum(grepl('[.]png$',figs)),10L); testthat::expect_equal(sum(grepl('[.]pdf$',figs)),10L)
})
