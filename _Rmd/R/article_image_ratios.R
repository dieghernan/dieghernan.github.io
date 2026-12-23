# Reserve space for local figures in the rendered article, without editing it.
update_article_image_ratios <- function(
  file,
  root = ".",
  registry = file.path(root, "_data", "article_image_ratios.yml")
) {
  lines <- readLines(file, encoding = "UTF-8", warn = FALSE)
  if (length(lines) && lines[1] == "---") {
    end <- match("---", lines[-1])
    if (!is.na(end)) {
      lines <- lines[-seq_len(end + 1)]
    }
  }
  markdown <- paste(lines, collapse = "\n")
  html <- commonmark::markdown_html(markdown)
  sources <- xml2::xml_attr(
    xml2::xml_find_all(
      xml2::read_html(
        paste0("<body>", html, "</body>"),
        encoding = "UTF-8",
        options = c("NONET", "NOERROR")
      ),
      "//img[@src]"
    ),
    "src"
  )
  # Liquid galleries expand this list into image tags after Markdown rendering.
  gallery <- regmatches(
    markdown,
    regexec(
      '\\{%[- ]*assign\\s+externalgallery\\s*=\\s*"([^"]+)"',
      markdown,
      perl = TRUE
    )
  )[[1]]
  if (length(gallery)) {
    sources <- c(sources, trimws(strsplit(gallery[2], ",", fixed = TRUE)[[1]]))
  }
  paths <- unique(sub(
    "^https://dieghernan\\.github\\.io(?=/)",
    "",
    sources,
    perl = TRUE
  ))
  paths <- paths[grepl("^/assets/img/[^?#]+$", paths)]
  # Resolve the source on disk but keep the URL spelling for the CSS selector.
  image_root <- normalizePath(
    file.path(root, "assets", "img"),
    winslash = "/",
    mustWork = FALSE
  )
  ratios <- list()
  for (path in paths) {
    local <- file.path(root, utils::URLdecode(substring(path, 2)))
    if (!file.exists(local) || dir.exists(local)) {
      next
    }
    local <- normalizePath(local, winslash = "/", mustWork = TRUE)
    if (!startsWith(local, paste0(image_root, "/"))) {
      next
    }
    info <- tryCatch(
      magick::image_info(magick::image_read(local))[1, ],
      error = function(error) NULL
    )
    if (is.null(info)) {
      next
    }
    ratios[[path]] <- paste(info$width, "/", info$height)
  }

  entries <- if (file.exists(registry)) yaml::read_yaml(registry) else list()
  key <- paste(basename(dirname(file)), basename(file), sep = "/")
  updated <- entries
  updated[[key]] <- if (length(ratios)) ratios[sort(names(ratios))] else NULL
  if (identical(entries, updated)) {
    return(invisible(registry))
  }
  if (length(updated)) {
    updated <- updated[sort(names(updated))]
  }
  # Write beside the registry so a failed write cannot leave partial YAML.
  temporary <- tempfile(tmpdir = dirname(registry))
  on.exit(unlink(temporary), add = TRUE)
  yaml::write_yaml(updated, temporary)
  if (!file.rename(temporary, registry)) {
    stop("Could not update article image ratios: ", registry, call. = FALSE)
  }
  invisible(registry)
}
