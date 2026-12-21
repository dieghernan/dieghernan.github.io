# Run from the repository root.
source("_Rmd/renderblog_v2.R")

styler::style_dir()

draft <- diegpost_draft_v2("pacific-centered-world-maps.Rmd")

markdown <- readLines(draft, warn = FALSE, encoding = "UTF-8")

# Cropping changes the social image dimensions, so measure the final WebP.
metadata <- rmarkdown::yaml_front_matter(draft)
image_path <- sub("^https://dieghernan[.]github[.]io/", "", metadata$social_image)
image_path <- sub("^/", "", image_path)
image_size <- dim(webp::read_webp(image_path))
markdown <- sub(
  "^social_image_width:.*$",
  paste("social_image_width:", image_size[2]),
  markdown
)
markdown <- sub(
  "^social_image_height:.*$",
  paste("social_image_height:", image_size[1]),
  markdown
)
writeLines(markdown, draft, useBytes = TRUE)
