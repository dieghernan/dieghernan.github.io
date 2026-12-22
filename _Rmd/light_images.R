# Light copies of the header and social images, for headers and listing cards.
#
# The full image stays in the article. The copy goes to assets/img/cards/ and
# the front matter points to it. renderblog_v2.R does this when it converts the
# figures. For any other page, run it from the repository root:
#
#   Rscript _Rmd/light_images.R collections/_projects/gifs.md
#
# For an image on another site, make the copy and set the path by hand:
#
#   source("_Rmd/light_images.R")
#   light_image("https://example.com/map.png", name = "my-map")
#
# Requires magick and rmarkdown.

light_site <- "https://dieghernan.github.io/"
light_dir <- "assets/img/cards/"
series_dir <- "assets/img/cards/series/"

# Write a WebP copy that fits in `width` x `height` and return its path.
light_image <- function(
  image,
  name = tools::file_path_sans_ext(basename(image)),
  width = 1200,
  height = 1400,
  quality = 80
) {
  dir.create(light_dir, recursive = TRUE, showWarnings = FALSE)
  output <- paste0(light_dir, name, ".webp")
  magick::image_read(image) |>
    # ">" only shrinks: smaller images keep their size.
    magick::image_resize(paste0(width, "x", height, ">")) |>
    magick::image_strip() |>
    magick::image_write(
      output,
      format = "webp",
      quality = quality,
      defines = c("webp:lossless" = "false", "webp:method" = "6")
    )
  output
}

# Local path of an image of the site, or NA for other sites.
light_local_path <- function(url) {
  path <- sub(paste0("^(", light_site, "|/)"), "", url)
  if (file.exists(path)) path else NA_character_
}

# Full image behind a light copy, or NA if it is not in the repository.
light_source <- function(path) {
  name <- tools::file_path_sans_ext(basename(path))
  files <- list.files(
    c("assets/img/blog", "assets/img/drafts", "assets/img/misc"),
    full.names = TRUE
  )
  files <- files[tools::file_path_sans_ext(basename(files)) == name]
  if (length(files)) files[1] else NA_character_
}

# Crop a header image to 16:9 for the Series page and return its path. Drafts
# are left out: the page shows their header image instead.
series_cover <- function(path, width = 800, height = 450, quality = 80) {
  source <- light_source(path)
  if (is.na(source)) {
    source <- path
  }
  if (startsWith(source, "assets/img/drafts/")) {
    return(NA_character_)
  }
  name <- tools::file_path_sans_ext(basename(path))
  output <- paste0(series_dir, name, ".webp")
  if (file.exists(output) && file.mtime(output) >= file.mtime(source)) {
    return(output)
  }
  dir.create(series_dir, recursive = TRUE, showWarnings = FALSE)
  size <- paste0(width, "x", height)
  magick::image_read(source) |>
    # Fill the frame, then keep its center, as object-fit: cover does.
    magick::image_resize(paste0(size, "^")) |>
    magick::image_crop(size, gravity = "center", repage = TRUE) |>
    magick::image_strip() |>
    magick::image_write(
      output,
      format = "webp",
      quality = quality,
      defines = c("webp:lossless" = "false", "webp:method" = "6")
    )
  output
}

# Index cards prefer the social cover, then fall back to the header cover.
update_listing_thumbnails <- function(root = ".") {
  root <- normalizePath(root, winslash = "/", mustWork = TRUE)
  documents <- list.files(
    file.path(root, "collections", c("_posts", "_projects")),
    pattern = "\\.(md|markdown)$",
    recursive = TRUE,
    full.names = TRUE,
    ignore.case = TRUE
  )
  covers <- unique(unlist(
    lapply(documents, function(file) {
      metadata <- rmarkdown::yaml_front_matter(file)
      for (field in c(
        "social_image",
        "og_image",
        "header_image",
        "header_img"
      )) {
        value <- metadata[[field]]
        if (
          is.character(value) && length(value) == 1L && nzchar(trimws(value))
        ) {
          return(trimws(value))
        }
      }
      NULL
    }),
    use.names = FALSE
  ))
  covers <- sub(
    "^https://dieghernan\\.github\\.io(?=/)",
    "",
    covers,
    perl = TRUE
  )
  covers <- covers[grepl("^/assets/img/[^?#]+\\.webp$", covers)]
  originals <- file.path(root, substring(covers, 2L))
  crops <- file.path(root, series_dir, basename(covers))
  smaller <- which(
    file.size(crops) > 0 & file.size(crops) < file.size(originals)
  )
  valid <- vapply(
    smaller,
    function(i) {
      tryCatch(
        {
          original <- magick::image_info(magick::image_read(originals[i]))
          crop <- magick::image_info(magick::image_read(crops[i]))
          nrow(original) == 1L &&
            original$width == 1200L &&
            nrow(crop) == 1L &&
            crop$width == 800L &&
            crop$height == 450L
        },
        error = function(error) FALSE
      )
    },
    logical(1)
  )
  thumbnails <- sort(covers[smaller[valid]], method = "radix")

  registry <- file.path(root, "_data", "listing_thumbnails.yml")
  if (
    file.exists(registry) && identical(yaml::read_yaml(registry), thumbnails)
  ) {
    return(invisible(thumbnails))
  }
  temporary <- tempfile(tmpdir = dirname(registry))
  on.exit(unlink(temporary), add = TRUE)
  yaml::write_yaml(thumbnails, temporary)
  if (!file.rename(temporary, registry)) {
    stop("Could not update listing thumbnails: ", registry, call. = FALSE)
  }
  invisible(thumbnails)
}

# Names, without extension, of the header and social images of a page.
light_covers <- function(file) {
  metadata <- rmarkdown::yaml_front_matter(file)
  urls <- unlist(metadata[c("header_image", "social_image")])
  unique(tools::file_path_sans_ext(basename(as.character(urls))))
}

# Return the path the front matter should use. Make the copy if it is missing
# or older than the full image.
light_version <- function(path, max_width = 1200, max_kb = 60) {
  if (startsWith(path, light_dir)) {
    source <- light_source(path)
    if (!is.na(source) && file.mtime(source) > file.mtime(path)) {
      light_image(source)
    }
    return(path)
  }
  info <- magick::image_info(magick::image_read(path))
  if (info$width[1] <= max_width && file.size(path) <= max_kb * 1024) {
    return(path)
  }
  output <- paste0(
    light_dir,
    tools::file_path_sans_ext(basename(path)),
    ".webp"
  )
  existed <- file.exists(output)
  if (existed && file.mtime(output) >= file.mtime(path)) {
    return(output)
  }
  light_image(path)
  # Not worth a second file unless it saves at least a quarter.
  if (!existed && file.size(output) > 0.75 * file.size(path)) {
    unlink(output)
    return(path)
  }
  output
}

# Replace a front matter value, including values folded over several lines.
light_set <- function(text, key, value) {
  sub(
    paste0("(?m)^", key, ":.*(?:\\n[ \\t]+.*)*"),
    paste0(key, ": ", value),
    text,
    perl = TRUE
  )
}

# Point the front matter of `files` to light images and update their size.
# Pass an Rmd and its Markdown together to keep them in step.
light_front_matter <- function(files) {
  for (file in files) {
    text <- readChar(file, file.size(file), useBytes = TRUE)
    Encoding(text) <- "UTF-8"
    crlf <- grepl("\r\n", text, fixed = TRUE)
    text <- gsub("\r\n", "\n", text, fixed = TRUE)
    end <- regexpr("\n---\n", text, fixed = TRUE)
    front <- substr(text, 1, end)
    body <- substring(text, end + 1)
    metadata <- rmarkdown::yaml_front_matter(file)

    paths <- list()
    for (key in c("header_image", "social_image")) {
      url <- metadata[[key]]
      if (!is.character(url) || length(url) != 1) {
        next
      }
      path <- light_local_path(url)
      if (is.na(path)) {
        next
      }
      paths[[key]] <- light_version(path)
      if (paths[[key]] != path) {
        front <- light_set(front, key, paste0(light_site, paths[[key]]))
      }
    }

    if (!is.null(metadata$series) && !is.null(paths$header_image)) {
      series_cover(paths$header_image)
    }

    # Social cards use social_image, or header_image without it.
    social <- if (is.null(metadata$social_image)) {
      paths$header_image
    } else {
      paths$social_image
    }
    if (!is.null(social)) {
      info <- magick::image_info(magick::image_read(social))
      front <- light_set(front, "social_image_width", info$width[1])
      front <- light_set(front, "social_image_height", info$height[1])
      front <- light_set(
        front,
        "social_image_type",
        paste0("image/", tolower(info$format[1]))
      )
    }

    text <- paste0(front, body)
    if (crlf) {
      text <- gsub("\n", "\r\n", text, fixed = TRUE)
    }
    writeBin(charToRaw(enc2utf8(text)), file)
    message(
      basename(file),
      ": ",
      if (length(paths)) {
        paste(unique(unlist(paths)), collapse = ", ")
      } else {
        "no local images"
      }
    )
  }
  invisible(files)
}

if (sys.nframe() == 0L) {
  light_front_matter(commandArgs(trailingOnly = TRUE))
}
