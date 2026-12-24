# Render posts from any working directory after sourcing this file.
.renderblog_v2_root <- local({
  script <- sys.frame(1)$ofile
  if (is.null(script)) {
    normalizePath(".", winslash = "/", mustWork = TRUE)
  } else {
    normalizePath(
      file.path(dirname(script), "..", ".."),
      winslash = "/",
      mustWork = TRUE
    )
  }
})

source(file.path(.renderblog_v2_root, "_Rmd", "R", "light_images.R"))
source(file.path(.renderblog_v2_root, "_Rmd", "R", "article_image_ratios.R"))

# Image cropping can leave a grayscale PNG. The WebP encoder needs RGB(A).
read_plot_png <- function(path) {
  pixels <- png::readPNG(path)
  size <- dim(pixels)
  if (length(size) == 2L) {
    return(array(rep(pixels, 3L), c(size, 3L)))
  }
  if (size[3] == 2L) {
    channels <- c(rep(pixels[,, 1], 3L), pixels[,, 2])
    return(array(channels, c(size[1:2], 4L)))
  }
  pixels
}

# Crop a figure, cap its width and replace the PNG with one WebP.
convert_plot <- function(path, options, root, covers) {
  if (isTRUE(options$fig.crop)) {
    if (!requireNamespace("magick", quietly = TRUE)) {
      stop("Install magick to crop figure margins.", call. = FALSE)
    }
    knitr::plot_crop(path)
  }
  if (!is.null(options$web_max_width)) {
    image <- magick::image_read(path)
    if (magick::image_info(image)$width > options$web_max_width) {
      image |>
        magick::image_resize(paste0(options$web_max_width, "x>")) |>
        magick::image_write(path, format = "png")
    }
  }
  converted <- sub("\\.png$", ".webp", path, ignore.case = TRUE)
  webp::write_webp(read_plot_png(path), converted)
  # Read back the result before removing the intermediate image.
  webp::read_webp(converted)
  unlink(path)
  # Headers and listing cards show a light copy of the cover.
  if (tools::file_path_sans_ext(basename(converted)) %in% covers) {
    light_version(sub(paste0(root, "/"), "", converted, fixed = TRUE))
  }
  converted
}

render_blog_v2 <- function(file, draft = FALSE, root = .renderblog_v2_root) {
  # Other encodings turn characters such as the middle dot into <U+00B7>.
  if (!isTRUE(l10n_info()[["UTF-8"]])) {
    stop(
      "R is not using UTF-8 (LC_CTYPE is ",
      Sys.getlocale("LC_CTYPE"),
      "). Unset LC_ALL, LC_CTYPE and LANG, then restart R.",
      call. = FALSE
    )
  }
  root <- normalizePath(root, winslash = "/", mustWork = TRUE)
  name <- sub("\\.[Rr]md$", "", basename(file))
  source_dir <- file.path(root, "_Rmd", if (draft) "drafts" else "")
  input <- file.path(source_dir, paste0(name, ".Rmd"))
  if (!file.exists(input)) {
    stop("Rmd file not found: ", input, call. = FALSE)
  }
  folder <- if (draft) "drafts" else "blog"
  output_dir <- file.path(
    root,
    "collections",
    if (draft) "_drafts" else "_posts"
  )
  image_dir <- paste0("assets/img/", folder, "/")
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(root, image_dir), recursive = TRUE, showWarnings = FALSE)

  # Image paths in light_images.R start at the repository root.
  old_wd <- setwd(root)
  on.exit(setwd(old_wd), add = TRUE)
  covers <- light_covers(input)

  # Figures with `gallery: true`, with their alternative text.
  featured <- character()
  feature <- function(path, options, number) {
    if (!draft && isTRUE(options$gallery)) {
      alt <- options$fig.alt
      alt <- if (length(alt)) rep_len(alt, number)[number] else NA_character_
      featured[sub(paste0(root, "/"), "", path, fixed = TRUE)] <<- alt
    }
  }

  # A theme_set() in one post must not reach the next one.
  old_theme <- ggplot2::theme_set(ggplot2::theme_gray())
  on.exit(ggplot2::theme_set(old_theme), add = TRUE)

  old_knit <- knitr::opts_knit$get()
  old_chunk <- knitr::opts_chunk$get()
  old_hooks <- knitr::knit_hooks$get()
  old_option_hooks <- knitr::opts_hooks$get()
  on.exit(
    {
      knitr::opts_knit$restore(old_knit)
      knitr::opts_chunk$restore(old_chunk)
      knitr::knit_hooks$restore(old_hooks)
      knitr::opts_hooks$restore(old_option_hooks)
    },
    add = TRUE
  )

  knitr::opts_knit$set(root.dir = root, base.dir = root)
  knitr::opts_chunk$set(
    tidy = "styler",
    fig.path = paste0(image_dir, name, "-"),
    dev = "ragg_png",
    fig.crop = TRUE,
    dpi = 200,
    web_max_width = 1200,
    convert_hidden = TRUE
  )
  knitr::render_markdown()
  knitr::opts_hooks$set(fig.path = function(options) {
    if (!startsWith(options$fig.path, image_dir)) {
      options$fig.path <- paste0(image_dir, basename(options$fig.path))
    }
    options
  })
  plot_hook <- knitr::knit_hooks$get("plot")
  knitr::knit_hooks$set(plot = function(x, options) {
    urls <- vapply(
      x,
      function(path) {
        local_path <- if (grepl("^([A-Za-z]:|/)", path)) {
          path
        } else {
          file.path(root, path)
        }
        if (grepl("\\.png$", path, ignore.case = TRUE)) {
          local_path <- convert_plot(local_path, options, root, covers)
          feature(local_path, options, max(options$fig.cur, 1L))
        }
        absolute <- normalizePath(local_path, winslash = "/", mustWork = TRUE)
        prefix <- paste0(root, "/")
        if (!startsWith(absolute, prefix)) {
          stop(
            "Generated image is outside the blog directory: ",
            absolute,
            call. = FALSE
          )
        }
        paste0(
          "https://dieghernan.github.io/",
          substring(absolute, nchar(prefix) + 1)
        )
      },
      character(1)
    )
    plot_hook(urls, options)
  })

  # knitr skips the plot hook for fig.show = "hide", so convert those here.
  knitr::knit_hooks$set(convert_hidden = function(before, options, envir) {
    if (before || !identical(options$fig.show, "hide")) {
      return(invisible())
    }
    count <- if (is.null(options$fig.num)) 0L else options$fig.num
    for (number in seq_len(count)) {
      local_path <- file.path(root, knitr::fig_path(".png", options, number))
      if (file.exists(local_path)) {
        feature(
          convert_plot(local_path, options, root, covers),
          options,
          number
        )
      }
    }
    invisible()
  })

  temporary <- tempfile(fileext = ".md")
  on.exit(unlink(temporary), add = TRUE)
  knitr::knit(input, output = temporary, envir = new.env(parent = globalenv()))
  output <- file.path(output_dir, paste0(name, ".md"))
  if (!file.copy(temporary, output, overwrite = TRUE)) {
    stop("Could not save Markdown: ", output, call. = FALSE)
  }
  # Point both files to the light cover and update its dimensions.
  light_front_matter(c(input, output))
  update_article_image_ratios(output, root)
  if (!draft) {
    if (length(featured)) {
      light_feature(featured)
    }
    light_gallery()
  }
  message("Post rendered: ", output)
  invisible(output)
}

diegpost_v2 <- function(file, root = .renderblog_v2_root) {
  render_blog_v2(file, root = root)
}

diegpost_draft_v2 <- function(file, root = .renderblog_v2_root) {
  render_blog_v2(file, draft = TRUE, root = root)
}
