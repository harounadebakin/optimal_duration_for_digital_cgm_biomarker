testthat::test_that('actual archive audit preserves coverage and window invariants', {
  root <- Sys.getenv('CGM_PROJECT_ROOT')
  archive <- Sys.getenv('CGM_ARCHIVE',file.path(root,'data/raw/cgmacros(1).zip'))
  testthat::expect_true(file.exists(archive))
  source(file.path(root,'R/data_audit.R'),local=TRUE)
  out <- tempfile(); on.exit(unlink(out,recursive=TRUE))
  a <- audit_archive(archive,out)
  testthat::expect_equal(nrow(a$participants),2*a$linkage$count[1])
  testthat::expect_true(all(a$daily$valid_minutes<=a$daily$grid_minutes))
  testthat::expect_true(all(a$windows$rolling>=a$windows$nonoverlap))
  for(x in split(a$windows,list(a$windows$device,a$windows$threshold))) {
    testthat::expect_true(all(diff(x$eligible[order(x$duration)])<=0))
  }
})
