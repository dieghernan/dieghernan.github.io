# Logo and icons of the site. Open the project in RStudio and select Source, or
# run from the repository root:
#
#   Rscript _misc/branding/logo.R
#
# This makes every icon from `logo.png` and `logo.svg`. To draw both again from
# the data, run draw_logo() in the console first. Later data can change the map.
#
# Requires magick. draw_logo() also needs eurostat, ggplot2, giscoR, ragg, sf and
# svglite.

logo_dir <- "_misc/branding"

# Population density of the NUTS 3 regions within 1,000 km of Andorra.
draw_logo <- function(folder = logo_dir) {
  regions <- giscoR::gisco_get_nuts(
    year = "2016",
    epsg = "3035",
    resolution = "3",
    nuts_level = "3"
  )
  countries <- giscoR::gisco_get_countries(
    year = "2016",
    epsg = "3035",
    resolution = "3"
  )
  andorra <- countries[which(countries$ISO3_CODE == "AND"), ]
  disc <- sf::st_geometry(andorra) |>
    sf::st_centroid(of_largest_polygon = TRUE) |>
    sf::st_buffer(1000000)

  density <- eurostat::get_eurostat("demo_r_d3dens", time_format = "num")
  # The name of the period column depends on the version of eurostat.
  period <- intersect(c("TIME_PERIOD", "time"), names(density))[1]
  density <- density[density[[period]] == 2018, ]
  breaks <- c(0, 25, 50, 100, 200, 500, 1000, 2500, 5000, 10000, 30000, Inf)
  regions$class <- cut(
    density$values[match(regions$NUTS_ID, density$geo)],
    breaks = breaks
  )

  sf::st_agr(countries) <- "constant"
  sf::st_agr(regions) <- "constant"
  land <- sf::st_intersection(countries, disc)
  regions <- sf::st_intersection(regions, disc)

  # Join the regions of each class and drop the details that an icon cannot
  # show, to keep the SVG light.
  simplify <- function(x) sf::st_simplify(x, dTolerance = 4000)
  land <- simplify(sf::st_union(land))
  regions <- stats::aggregate(regions["class"], list(regions$class), head, 1) |>
    simplify()

  # theme_void() alone draws no frame around the disc. The outline of each class
  # covers the gaps that simplifying leaves.
  logo <- ggplot2::ggplot() +
    ggplot2::geom_sf(data = disc, fill = "black") +
    ggplot2::geom_sf(data = land, fill = "grey10", colour = "grey10") +
    ggplot2::geom_sf(
      data = regions,
      ggplot2::aes(fill = class, colour = class),
      linewidth = 0.2,
      show.legend = FALSE
    ) +
    ggplot2::scale_fill_manual(
      values = hcl.colors(10, "Spectral", rev = TRUE),
      aesthetics = c("fill", "colour")
    ) +
    ggplot2::theme_void()

  devices <- list(logo.png = ragg::agg_png, logo.svg = svglite::svglite)
  for (name in names(devices)) {
    ggplot2::ggsave(
      file.path(folder, name),
      logo,
      device = devices[[name]],
      width = 4,
      height = 4,
      dpi = 300,
      bg = "transparent"
    )
  }
  invisible(folder)
}

# Make the icons that the pages and the web manifest use.
make_icons <- function(logo = logo_dir, folder = "assets/img/favicons") {
  image <- magick::image_read(file.path(logo, "logo.png"))
  resize <- function(size) {
    magick::image_resize(image, paste0(size, "x", size, "!")) |>
      magick::image_strip()
  }

  # The navbar shows the first one and the manifest lists the others.
  android <- c(72, 192, 512)
  icons <- c(
    setNames(android, paste0("android-chrome-", android, "x", android)),
    "apple-touch-icon" = 180
  )
  for (name in names(icons)) {
    # A palette of 256 colors makes the files about three times lighter.
    resize(icons[[name]]) |>
      magick::image_quantize(max = 256, colorspace = "sRGB", dither = FALSE) |>
      magick::image_write(
        file.path(folder, paste0(name, ".png")),
        format = "png"
      )
  }

  # Android crops this one to its own shape: the logo stays inside the central
  # circle, 80% of the width, that is always visible.
  magick::image_blank(512, 512, color = "black") |>
    magick::image_composite(resize(448), gravity = "center") |>
    magick::image_quantize(max = 256, colorspace = "sRGB", dither = FALSE) |>
    magick::image_write(
      file.path(folder, "maskable-512x512.png"),
      format = "png8"
    )

  # Browsers also ask for this one at the root of the site.
  magick::image_join(lapply(c(48, 32, 16), resize)) |>
    magick::image_write("favicon.ico", format = "ico")
  file.copy(
    file.path(logo, "logo.svg"),
    file.path(folder, "favicon.svg"),
    overwrite = TRUE
  )
  message("Icons made in ", folder)
  invisible(folder)
}

make_icons()
