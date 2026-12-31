# Light copies of the header and social images, for headers and listing cards.
#
# The full image stays in the article. The copy goes to assets/img/cards/ and
# the front matter points to it. renderblog_v2.R does this when it converts the
# figures. For any other page, run it from the repository root:
#
#   Rscript _Rmd/R/light_images.R collections/_projects/gifs.md
#
# For an image on another site, make the copy and set the path by hand:
#
#   source("_Rmd/R/light_images.R")
#   light_image("https://example.com/map.png", name = "my-map")
#
# Requires magick, rmarkdown and yaml.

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

# Crop a cover to 16:9 for the listings and the Series page and return its path.
# Drafts are left out: those pages show their full cover instead.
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

# Make the 800 px copies that the gallery shows for the featured plots. The
# full image opens on click. `_data/gallery_previews.yml` pairs both files.
light_gallery <- function() {
  previews <- list()
  for (path in list.files("assets/img/feat", full.names = TRUE)) {
    name <- paste0("gallery/", tools::file_path_sans_ext(basename(path)))
    output <- paste0(light_dir, name, ".webp")
    if (!file.exists(output) || file.mtime(output) < file.mtime(path)) {
      dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
      light_image(path, name = name, width = 800, height = 1200)
    }
    # Not worth a second file unless it saves at least a quarter.
    if (file.size(output) > 0.75 * file.size(path)) {
      unlink(output)
      next
    }
    previews[[paste0("/", path)]] <- paste0("/", output)
  }
  yaml::write_yaml(previews, "_data/gallery_previews.yml")
  invisible(previews)
}

# Add figures to the gallery: copy them to assets/img/feat/ and write their
# alternative text in the page. `figures` holds the texts, named by path.
light_feature <- function(figures, page = "_pages/gallery.md") {
  text <- readChar(page, file.size(page), useBytes = TRUE)
  Encoding(text) <- "UTF-8"
  crlf <- grepl("\r\n", text, fixed = TRUE)
  text <- gsub("\r\n", "\n", text, fixed = TRUE)
  known <- rmarkdown::yaml_front_matter(page)$gallery_alts
  entry_end <- ": >-(?:\\n    .*)+"
  for (path in names(figures)) {
    copy <- file.path("assets/img/feat", basename(path))
    if (!identical(unname(tools::md5sum(copy)), unname(tools::md5sum(path)))) {
      file.copy(path, copy, overwrite = TRUE)
    }
    key <- paste0("/", copy)
    alt <- gsub("\\s+", " ", trimws(figures[[path]]))
    if (is.na(alt) || !nzchar(alt)) {
      warning("No fig-alt for the gallery: ", path, call. = FALSE)
      next
    }
    if (identical(known[[key]], alt)) {
      next
    }
    entry <- paste0(
      "  \"",
      key,
      "\": >-\n",
      paste0("    ", strwrap(alt, 75), collapse = "\n")
    )
    # Replace its entry, or add one after the last figure of the blog.
    old <- regexpr(
      paste0("  \"\\Q", key, "\\E\"", entry_end),
      text,
      perl = TRUE
    )
    if (old < 0) {
      all <- gregexpr(
        paste0("  \"/assets/img/feat/[^\"]+\"", entry_end),
        text,
        perl = TRUE
      )[[1]]
      if (all[1] < 0) {
        stop("No gallery_alts entries to extend in ", page, call. = FALSE)
      }
      last <- length(all)
      cut <- all[last] + attr(all, "match.length")[last] - 1L
      text <- paste0(
        substr(text, 1, cut),
        "\n",
        entry,
        substring(text, cut + 1L)
      )
    } else {
      text <- paste0(
        substr(text, 1, old - 1L),
        entry,
        substring(text, old + attr(old, "match.length"))
      )
    }
    message("Gallery: ", copy)
  }
  if (crlf) {
    text <- gsub("\n", "\r\n", text, fixed = TRUE)
  }
  writeBin(charToRaw(enc2utf8(text)), page)
  invisible(figures)
}

# Set image_small, which listings show instead of the cover, to its 16:9 crop.
# Phones also show it in the header when both images are the same. The band of
# a post frames it alike, but the full photo of a project would look blurred.
light_small <- function(front, cover, header = NULL, project = FALSE) {
  crop <- paste0(
    series_dir,
    tools::file_path_sans_ext(basename(cover)),
    ".webp"
  )
  # As in light_version(), only when it saves at least a quarter.
  lighter <- file.exists(crop) && file.size(crop) <= 0.75 * file.size(cover)
  if (!lighter || (project && identical(cover, header))) {
    return(sub("(?m)^image_small:.*\\n", "", front, perl = TRUE))
  }
  value <- paste0(light_site, crop)
  if (grepl("(?m)^image_small:", front, perl = TRUE)) {
    return(light_set(front, "image_small", value))
  }
  sub(
    "(?m)^(header_image:.*(?:\\n[ \\t]+.*)*)",
    paste0("\\1\nimage_small: ", value),
    front,
    perl = TRUE
  )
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

# Measure the actual header, which may differ from the social card.
light_header_dimensions <- function(front, path) {
  info <- magick::image_info(magick::image_read(path))
  for (dimension in c("height", "width")) {
    key <- paste0("header_image_", dimension)
    value <- info[[dimension]][1]
    if (grepl(paste0("(?m)^", key, ":"), front, perl = TRUE)) {
      front <- light_set(front, key, value)
    } else {
      front <- sub(
        "(?m)^(header_image:.*(?:\\n[ \\t]+.*)*)",
        paste0("\\1\n", key, ": ", value),
        front,
        perl = TRUE
      )
    }
  }
  front
}

# Point the front matter of files to light images and update their size.
# Pass an Rmd and its Markdown together to keep them in step.
light_front_matter <- function(files, header_only = FALSE) {
  for (file in files) {
    text <- readChar(file, file.size(file), useBytes = TRUE)
    Encoding(text) <- "UTF-8"
    crlf <- grepl("\r\n", text, fixed = TRUE)
    text <- gsub("\r\n", "\n", text, fixed = TRUE)
    end <- regexpr("\n---\n", text, fixed = TRUE)
    if (end < 0) {
      stop("Missing front matter delimiter in ", file, call. = FALSE)
    }
    front <- substr(text, 1, end)
    body <- substring(text, end + 1)
    metadata <- rmarkdown::yaml_front_matter(file)

    paths <- list()
    keys <- if (header_only) {
      "header_image"
    } else {
      c("header_image", "social_image")
    }
    for (key in keys) {
      url <- metadata[[key]]
      if (!is.character(url) || length(url) != 1) {
        next
      }
      path <- light_local_path(url)
      if (is.na(path)) {
        if (startsWith(url, light_site) || startsWith(url, "/")) {
          warning(
            basename(file),
            ": no file for ",
            key,
            ": ",
            url,
            call. = FALSE
          )
        }
        next
      }
      paths[[key]] <- if (header_only) path else light_version(path)
      if (paths[[key]] != path) {
        front <- light_set(front, key, paste0(light_site, paths[[key]]))
      }
    }

    if (!is.null(paths$header_image)) {
      front <- light_header_dimensions(front, paths$header_image)
    }
    if (
      !header_only && !is.null(metadata$series) && !is.null(paths$header_image)
    ) {
      series_cover(paths$header_image)
    }

    # Social cards use social_image, or header_image without it.
    social <- if (is.null(metadata$social_image)) {
      paths$header_image
    } else {
      paths$social_image
    }
    if (!header_only && !is.null(social)) {
      series_cover(social)
      info <- magick::image_info(magick::image_read(social))
      front <- light_set(front, "social_image_width", info$width[1])
      front <- light_set(front, "social_image_height", info$height[1])
      front <- light_set(
        front,
        "social_image_type",
        paste0("image/", tolower(info$format[1]))
      )
      front <- light_small(
        front,
        social,
        header = paths$header_image,
        project = grepl("_projects/", file, fixed = TRUE)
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
