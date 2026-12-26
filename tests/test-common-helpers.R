testthat::test_that("shared devtools wrappers load lazily and retain their definitions", {
  common_path <- normalizePath(if (file.exists("common.R")) "common.R" else "../common.R")

  result <- callr::r(function(common_path) {
    library(purrr)
    expressions <- parse(common_path)
    wrappers <- expressions[vapply(expressions, function(expr) {
      is.call(expr) &&
        identical(expr[[1]], as.name("delayedAssign")) &&
        as.character(expr[[2]]) %in% c("check_quietly", "install_quietly")
    }, logical(1))]
    stopifnot(length(wrappers) == 2, !"devtools" %in% loadedNamespaces())

    env <- new.env()
    for (expr in wrappers) eval(expr, env)
    unloaded <- !"devtools" %in% loadedNamespaces()

    equivalent <- vapply(c("check_quietly", "install_quietly"), function(name) {
      actual <- get(name, envir = env)
      original <- purrr::quietly(get(sub("_quietly$", "", name), envir = asNamespace("devtools")))
      identical(formals(actual), formals(original)) &&
        identical(body(actual), body(original)) &&
        identical(get(".f", envir = environment(actual)), get(".f", envir = environment(original)))
    }, logical(1))

    c(unloaded = unloaded, equivalent)
  }, args = list(common_path))

  testthat::expect_true(all(result))
})

testthat::test_that("shared setup avoids unused package attachments", {
  common_path <- if (file.exists("common.R")) "common.R" else "../common.R"
  common_lines <- readLines(common_path)

  testthat::expect_false(any(grepl("^library\\((webshot|htmlwidgets|stringr|tweetrmd)\\)", common_lines)))
  testthat::expect_true(any(grepl("webshot::webshot", common_lines, fixed = TRUE)))

  fitting_path <- file.path(dirname(normalizePath(common_path)), "1002_fitting.Rmd")
  fitting_lines <- readLines(fitting_path)
  testthat::expect_true(any(grepl("library(tweetrmd)", fitting_lines, fixed = TRUE)))
})
