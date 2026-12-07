Sys.setenv(CGM_PROJECT_ROOT=getwd())
testthat::test_file('tests/testthat/test-audit.R',stop_on_failure=TRUE)

testthat::test_file("tests/testthat/test-preprocessing.R",stop_on_failure=TRUE)

testthat::test_file("tests/testthat/test-smoothing.R",stop_on_failure=TRUE)

testthat::test_file("tests/testthat/test-eda.R",stop_on_failure=TRUE)

testthat::test_file("tests/testthat/test-multilevel.R",stop_on_failure=TRUE)

testthat::test_file("tests/testthat/test-reliability.R",stop_on_failure=TRUE)

testthat::test_file('tests/testthat/test-phase10.R',stop_on_failure=TRUE)
