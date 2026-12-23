# Run from the repository root. Pass Rmd filenames to select drafts.
source("_Rmd/R/renderblog_v2.R")

drafts <- commandArgs(trailingOnly = TRUE)
if (!length(drafts)) {
  drafts <- c(
    "pacific-centered-world-maps.Rmd"
    # "better-hillshading-R.Rmd"
  )
}

draft_image_path <- "assets/img/drafts/"
draft_image_url <- paste0("https://dieghernan.github.io/", draft_image_path)

for (draft in drafts) {
  input <- file.path("_Rmd", "drafts", basename(draft))
  styler::style_file(input)
  output <- diegpost_draft_v2(draft)

  # Drafts are previewed on a local server, so their images use local paths.
  lines <- readLines(output, warn = FALSE, encoding = "UTF-8")
  lines <- gsub(
    paste0('src="', draft_image_url),
    'src="/assets/img/drafts/',
    lines,
    fixed = TRUE
  )
  writeLines(lines, output, useBytes = TRUE)
  gc()
}
