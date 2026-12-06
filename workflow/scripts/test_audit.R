Sys.setenv(CGM_PROJECT_ROOT=getwd())
testthat::test_file('tests/testthat/test-audit.R',stop_on_failure=TRUE)
