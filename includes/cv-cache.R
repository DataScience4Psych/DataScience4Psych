# Record software versions once, after the chapter's packages are loaded.
cv_packages <- sort(loadedNamespaces())
cv_versions <- vapply(cv_packages, getNamespaceVersion, character(1))

# knitr checks the chunk code. Also check the data, folds and model inputs.
cv_cache <- function(...) {
  list(
    r_version = R.version.string,
    packages = cv_versions,
    inputs = list(...)
  )
}
