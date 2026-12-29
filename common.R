# Start with the shared book settings, metadata and media helpers.
source("common-media.R")

# Analysis chapters also use the tidyverse.
library(tidyverse)

# Call once after loading packages in chapters that cache model results.
get_cache_versions <- function() {
  packages <- sort(loadedNamespaces())
  vapply(packages, getNamespaceVersion, character(1))
}

# knitr checks the chunk code. Also track the software and upstream inputs.
chapter_cache <- function(...) {
  list(
    r_version = R.version.string,
    packages = chapter_versions,
    inputs = list(...)
  )
}
