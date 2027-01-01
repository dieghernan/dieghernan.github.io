---
series:
  - id: hillshade
    order: 2
last_modified_at: 2026-10-25
title: >-
  Hillshade, colors and marginal plots with <strong>tidyterra</strong> (II)
subtitle: "The rain in Spain does not stay mainly in the plain"
excerpt: "Add marginal plots to a SpatRaster map on ggplot2"
syndication:
  - https://www.r-bloggers.com/2022/12/hillshade-colors-and-marginal-plots-with-tidyterra-ii/
  - https://dev.to/dieghernan/hillshade-colors-and-marginal-plots-with-tidyterra-ii-h9g
  - https://oneworldwithr.substack.com/p/202212_tidyterra-hillshade-2
tags:
  - hillshading
  - tidyterra
  - terra
  - maps
  - ggplot2
  - inset-maps
  - mapSpain
  - rspatial
  - rstats
  - music
  - r-bloggers
output:
  md_document:
    variant: gfm
    preserve_yaml: yes
header_image: https://dieghernan.github.io/assets/img/cards/20221212_finalplot-1.webp
header_image_alt: >-
  Map of mean annual precipitation in Spain with hillshade and marginal bar
  profiles above and to the right. Colors encode rainfall; the profiles
  summarize east-west and north-south means.
header_image_width: 1200
header_image_height: 1147
image_small: https://dieghernan.github.io/assets/img/cards/series/20221212_finalplot-1.webp
description: >-
  Map precipitation in Spain with hillshade and marginal profiles using terra,
  tidyterra and ggplot2.
schema_image:
  - https://dieghernan.github.io/assets/img/blog/20221212_finalplot-1.webp
  - https://dieghernan.github.io/assets/img/blog/20221212_precip_end-1.webp
social_image: https://dieghernan.github.io/assets/img/cards/20221212_finalplot-1.webp
social_image_width: 1200
social_image_height: 1147
social_image_type: image/webp
social_image_alt: >-
  Map of mean annual precipitation in Spain with hillshade and marginal bar
  profiles above and to the right. Colors encode rainfall; the profiles
  summarize east-west and north-south means.
seo_title: "Precipitation maps with tidyterra and marginal plots: One World"
social_title: "Precipitation maps with tidyterra and marginal plots"
---



<div role="note" aria-label="Note" class="callout-note" markdown="1">
**Updated on October 25, 2026:** The elevation and precipitation maps now use
**ggblend** to multiply their colors with the hillshade, following [Barney
Harris's blending
adventure](https://barney.fly.dev/2026/01/27/ggplot2-blending-adventure/). The
map and marginal profiles now share the same precipitation palette and limits.
Dominic Royé also demonstrates how to use **ggblend** in [Hillshade
effects](https://dominicroye.github.io/blog/hillshade-effect/).
</div>

*This is the second post of the series "Hillshade, colors and marginal plots
with **tidyterra**". In this post, I explore an approach for annotating marginal
plots on a **ggplot2** map of a SpatRaster, including information about the
values by longitude and latitude. See [the first post of the
series](https://dieghernan.github.io/202210_tidyterra-hillshade/).*

If you love watching classic movies, especially from Hollywood's Golden Age, you
may recognize the following lyrics:

> The rain in Spain stays mainly in the plain!
>
> By George, she's got it! By George, she's got it!
>
> Now, once again where does it rain? On the plain! On the plain!
>
> And where's that soggy plain? In Spain! In Spain!
>
> The rain in Spain stays mainly in the plain!
>
> The rain in Spain stays mainly in the plain!

{% include snippets/video.html id="uVmU3iANbgk" provider="youtube" video_res="hqdefault"
   name="My Fair Lady - The Rain In Spain"
   thumbnail_url="https://i.ytimg.com/vi/uVmU3iANbgk/hqdefault.jpg"
   upload_date="2008-08-06T02:46:17-07:00"
   description="The Rain in Spain musical scene from My Fair Lady (1964), featuring Audrey Hepburn, Rex Harrison and Stanley Holloway."
   duration="PT2M36S" %}

This emphatic statement is made in [*My Fair Lady
(1964)*](https://en.wikipedia.org/wiki/My_Fair_Lady_(film)) by Audrey Hepburn,
Rex Harrison and Stanley Holloway. But as a Spaniard, I can tell you it is
**completely false**.

The rain in Spain stays mainly in the north, most notably in Galicia. And I can
prove it!

In this post, I overlay a SpatRaster showing mean precipitation data with an
extra set of plots on the margin to identify where the rain in Spain stays
(mainly).

## Libraries

In this post, we will use the following libraries:


``` r
## Libraries

# Data manipulation
library(terra)
library(tidyterra)
library(dplyr)

# Get the data
library(geodata)
library(mapSpain)

# Plotting
library(ggplot2)
library(scales)
library(cowplot)
library(colorspace)
library(ggblend)

# Define a common theme for the maps.
background <- "#f8f8ff"
ink <- "grey10"
map_title <- "inter-tight"
map_regular <- "inter"

sysfonts::font_add_google("Inter Tight", family = map_title)
sysfonts::font_add_google("Inter", family = map_regular)
showtext::showtext_opts(dpi = knitr::opts_chunk$get("dpi"))
showtext::showtext_auto()

# Let cowplot measure the registered fonts when assembling the panels.
cowplot::set_null_device(function(width, height) {
  cowplot::agg_null_device(width, height)
  grid::grid.newpage()
})

theme_set(
  theme(
    text = element_text(family = map_regular),
    plot.background = element_rect(fill = background, colour = NA),
    panel.background = element_rect(fill = background, colour = NA),
    plot.title = element_text(family = map_title, face = "bold", colour = ink),
    legend.title = element_text(family = map_title, face = "bold"),
    strip.text = element_text(family = map_title, face = "bold"),
    plot.subtitle = element_text(colour = ink, margin = margin(t = 5, b = 5)),
    plot.caption = element_text(colour = "grey40", hjust = 0),
    plot.margin = margin(10, 10, 10, 10),
    legend.background = element_blank()
  )
)
```

## The plain in Spain

The plain (or as we call it, *La Meseta Central*) covers a large area of inland
Spain, with a mean altitude of 650 meters above sea level.

I didn't find any accurate spatial data file with the bounds of the plain, so
for this case I would approximate it using a mixture of political borders
(historically the *Meseta* is associated with Castile and Madrid) and elevation
data to get a rough shape.


``` r
# Using mapSpain
the_plain <- esp_get_prov(
  c(
    "Madrid", "Castilla-La Mancha",
    "Extremadura", "Castilla y Leon",
    "Teruel"
  ),
  epsg = 4326, resolution = 1
) |>
  mutate(the_plain = TRUE) |>
  group_by(the_plain) |>
  # Combine
  summarise() |>
  # To terra, until this step was sf
  vect()

# Get altitude

# I use here a local directory to cache downloaded files on my PC.
# Modify this to your likes, e.g. using
# mydir <- tempdir()

mydir <- "~/R/mapslib/misc"

r_init <- elevation_30s("ESP", path = mydir)

# For better handling we set here the names
names(r_init) <- "alt"

# We don't want values lower than 0 on the raster
r <- r_init |>
  mutate(alt = pmax(0, alt))

# Now intersect the raster and the vector and filter by range

exploded <- r |>
  crop(the_plain, mask = TRUE) |>
  # Let's define here a range of elevations
  filter(alt > 600 & alt < 1100) |>
  drop_na() |>
  as.polygons(dissolve = TRUE, na.rm = TRUE) |>
  # Aggregate first
  aggregate() |>
  # Explode vectors
  disagg() |>
  # And fill holes
  fillHoles()

# Select biggest polygons (area bigger than 50 kms 2)
r_plain <- exploded
# Add an attribute before filtering polygons without an attribute table
r_plain$area <- expanse(r_plain)
r_plain <- r_plain |>
  filter(area > 50000**2) |>
  # And convert to lines
  as.lines()

ggplot(r_plain) +
  geom_spatvector(color = "red")
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_plan_alt-1.webp" alt="Map of plateau outlines in Spain, extracted from terrain between 600 and 1,100 meters above sea level." width="100%" />

We can create a new plot similar to the one produced in the [previous
post](https://dieghernan.github.io/202210_tidyterra-hillshade/) to identify the
plain. First, I create a base layer with a representation of the hillshade,
which we will reuse later:


``` r
# Creating hillshade

slope <- terrain(r, "slope", unit = "radians")
aspect <- terrain(r, "aspect", unit = "radians")

# Multi-shadow
hill <- shade(slope, aspect, 45, direction = c(225, 270, 315, 360)) |>
  mean(na.rm = TRUE)

# Stretching
q <- as.numeric(quantile(values(hill), c(0.05, 0.95), na.rm = TRUE))

hill <- clamp((hill - q[1]) / diff(q), 0, 1)

# normalize names
names(hill) <- "shades"

# Hillshading palette
pal_greys <- hcl.colors(1000, "Grays")

# Index of color by cell
index <- hill |>
  mutate(index_col = rescale(shades, to = c(1, length(pal_greys)))) |>
  mutate(index_col = round(index_col)) |>
  pull(index_col)

# Get cols
vector_cols <- pal_greys[index]

# Need to avoid resampling
# and don't use aes

# Base hill plot
hill_plot <- ggplot() +
  geom_spatraster(
    data = hill, fill = vector_cols, maxcell = Inf,
    alpha = 1
  )

hill_plot
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_hill-1.webp" alt="Grayscale hillshade map of mainland Spain and the Balearic Islands, showing mountain ranges through light and shadow." width="100%" />

As in the updated first post, we resolve the thematic raster's colors before
combining it with the hillshade. This helper keeps the original scale underneath
the blend to generate the legend. The opaque thematic layer inside the blend
covers it, and the hillshade adds texture. The legend shows the palette before
shading. We use **ragg** to render these compositing groups.


``` r
# Blend a thematic raster with the fixed hillshade colors
blend_hillshade <- function(data, fill_scale) {
  stopifnot(compareGeom(data, hill))
  thematic_plot <- ggplot() +
    geom_spatraster(data = data, maxcell = Inf) +
    fill_scale
  thematic_fill <- ggplot_build(thematic_plot)$data[[1]]$fill
  stopifnot(
    length(thematic_fill) == ncell(data),
    length(vector_cols) == ncell(hill)
  )

  # The layer underneath supplies the scale and legend
  thematic_plot +
    (list(
      geom_spatraster(data = data, fill = thematic_fill, maxcell = Inf),
      geom_spatraster(
        data = hill, fill = vector_cols, maxcell = Inf
      )
    ) |>
      ggblend::blend("multiply"))
}
```

And finally we blend the altitude with the hillshade. The plain should be quite
visible even without plotting the outline.


``` r
# Overlaying and theming

# Aware of limits of the raster

alt_limits <- minmax(r) |> as.vector()
# Round to lower and higher 500 integer with a min of 0
alt_limits <- pmax(
  c(floor(alt_limits[1] / 500), ceiling(alt_limits[2] / 500)) * 500,
  0
)

alt_limits
#> [1]    0 3500

base_text_size <- 9

alt_palette <- subset(hypsometric_tints_db, pal == "wiki-schwarzwald-cont")
alt_scale <- scale_fill_hypso_tint_c(
  palette = "wiki-schwarzwald-cont",
  limits = alt_limits,
  values = rescale(alt_palette$limit, to = alt_limits),
  na.value = NA,
  breaks = seq(0, 3500, 250),
  labels = label_comma()
)

plot_esp <- blend_hillshade(r, alt_scale) +
  guides(fill = guide_legend(
    title = "   m.",
    title.position = "top",
    keywidth = .5,
    reverse = TRUE,
    override.aes = list(alpha = 1)
  )) +
  labs(
    title = "Elevation of Spain",
    subtitle = "The plain in green"
  ) +
  theme(
    plot.title = element_text(
      family = map_title, face = "bold", size = base_text_size * 1.5,
      hjust = 0.5
    ),
    plot.subtitle = element_text(
      size = base_text_size * 0.9,
      hjust = 0.5
    ),
    plot.caption = element_text(
      margin = margin(t = base_text_size * 3),
      face = "italic"
    ),
    axis.line = element_blank(),
    axis.ticks = element_blank(),
    axis.text = element_blank(),
    panel.grid = element_blank(),
    legend.key = element_rect("grey50"),
    legend.text = element_text(hjust = 0),
    legend.position = "left"
  )

plot_esp
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_hill_overlay-1.webp" alt="Relief map of Spain combining hillshade with elevation colors to distinguish mountain ranges from lower terrain." width="100%" />

## The rain in Spain

Let's check now whether the rain falls mainly in the plain or not. We use here
`geodata::worldclim_country()` to get the mean monthly precipitation by from
[WorldClim](https://www.worldclim.org/):


``` r
# Precipitation of Spain

# Get precip data
precip <- geodata::worldclim_country("ESP", "prec", mydir)

precip
#> class       : SpatRaster
#> size        : 1980, 2760, 12  (nrow, ncol, nlyr)
#> resolution  : 0.008333333, 0.008333333  (x, y)
#> extent      : -18.5, 4.5, 27.5, 44  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source      : ESP_wc2.1_30s_prec.tif
#> names       : ESP_w~rec_1, ESP_w~rec_2, ESP_w~rec_3, ESP_w~rec_4, ESP_w~rec_5, ESP_w~rec_6, ...
#> min values  :           0,           1,           1,           0,           0,           0, ...
#> max values  :         296,         255,         199,         166,         181,         140, ...
```

We have now a SpatRaster with 12 layers representing the value of each month. So
we now just add the values by cell to get the annual mean. Note that we also
need to normalize the SpatRaster to the projection, extent and resolution of our
`hill` object:


``` r
# Sum all layers
precip_avg <- sum(precip)

precip_avg
#> class       : SpatRaster
#> size        : 1980, 2760, 1  (nrow, ncol, nlyr)
#> resolution  : 0.008333333, 0.008333333  (x, y)
#> extent      : -18.5, 4.5, 27.5, 44  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source(s)   : memory
#> name        :  sum
#> min value   :    8
#> max value   : 2055

compare_spatrasters(precip_avg, hill)

# Align raster using hill

precip_avg_mask <- precip_avg |>
  project(hill) |>
  crop(hill) |>
  mask(hill)

# Normalize
names(precip_avg_mask) <- "prec"

compare_spatrasters(precip_avg_mask, hill)

autoplot(precip_avg_mask)
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_prepare_precip-1.webp" alt="Map of mean annual precipitation in mainland Spain and the Balearic Islands. Higher values occur along the northern coast and lower values in the southeast." width="100%" />

### Creating a modified palette

We can now start representing our precipitation map. I chose here to create a
custom palette with **colorspace** to better highlight the differences:


``` r
mypal <- sequential_hcl(
  n = 16,
  h = c(320, 80),
  c = c(60, 65, 20),
  l = c(30, 95), power = c(0.7, 1.3),
  rev = TRUE
)

withr::with_par(list(family = map_regular), show_col(mypal))
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_mypal-1.webp" alt="Grid of 16 color swatches with hexadecimal labels, forming a precipitation palette from pale yellow through green and blue to purple." width="100%" />

And now we can create the final map showing if *the rain in Spain stays mainly
in the plain*:


``` r
# Precipitation limits, rounded to 100
prec_limits <- floor(as.vector(minmax(precip_avg_mask)) / 100) * 100 + c(0, 100)

# Reuse this scale for the map and both marginal profiles
precip_scale <- scale_fill_gradientn(
  colours = mypal,
  limits = prec_limits,
  na.value = NA,
  labels = label_comma(),
  breaks = seq(0, prec_limits[2], 250)
)

meteo_plot <- blend_hillshade(precip_avg_mask, precip_scale) +
  geom_spatvector(
    data = r_plain, color = alpha("black", 0.7),
    linewidth = .1
  ) +
  guides(fill = guide_legend(
    direction = "horizontal",
    keyheight = .5,
    keywidth = unit(0.4, "in"),
    theme = theme(
      legend.title.position = "right",
      legend.text.position = "bottom"
    ),
    nrow = 1,
    title = " mm.",
    override.aes = list(alpha = 1)
  )) +
  labs(
    title = "Mean annual precipitation of Spain",
    subtitle = "The rain in Spain does not stay mainly in the plain"
  ) +
  theme(
    plot.title = element_text(
      family = map_title, face = "bold", size = base_text_size * 1.5,
      hjust = 0.5
    ),
    plot.subtitle = element_text(
      size = base_text_size,
      hjust = 0.5
    ),
    axis.text = element_text(size = base_text_size * 0.7, face = "italic"),
    legend.key = element_rect("grey50"),
    legend.position = "bottom",
    legend.title = element_text(size = base_text_size * .7),
    legend.text = element_text(size = base_text_size * .7),
    legend.key.spacing.x = unit(0, "pt")
  )

meteo_plot
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_precip_end-1.webp" alt="Map of mean annual precipitation in Spain with hillshade beneath the color layer. Wetter northern and northwestern areas contrast with the drier southeast." width="100%" />

We can now see that the rain in Spain falls mainly on the Atlantic coast
(northern Spain) and specifically in Galicia. That's why in Spanish the lyrics
*The rain in Spain stays mainly in the plain* were translated into:

> La lluvia en Sevilla es una pura maravilla.

That can be translated as *"The rain in Seville is a true marvel"*. And it is,
indeed. Seville (located in the south on the [Guadalquivir
Valley](https://goo.gl/maps/V8ZrDjrA74CTknYb7)) has circa 50 rainy days per
year, featuring very hot and dry summers.

{% include snippets/spotify.html id="6E5hMCINTY7eAQdcMzCTgY" title="The Rain in Spain from My Fair Lady on Spotify" %}

## Marginal plots (finally)

We can now start profiling our final plot. The idea is to create two bar charts,
representing the value to be plotted (in this case, mean annual precipitation)
by longitude and latitude.

The map and both profiles use `precip_scale`, with the same opaque colors and
explicit limits. Hillshade changes the map's brightness, while the profiles show
the unshaded palette. The means are calculated from the precipitation values,
before any color mapping or blending.

But first we add some additional margins and axis titles to the main plot, so we
can insert those marginal plots easily on our main plot:


``` r
# Now we can add titles on the secondary axis

plot_main <- meteo_plot +
  xlab("") +
  ylab("") +
  # titles on secondary axis, for later
  scale_x_continuous(sec.axis = dup_axis(
    name = "avg. precipitation by longitude"
  )) +
  scale_y_continuous(sec.axis = dup_axis(
    name = "avg. precipitation by latitude"
  )) +
  theme(
    axis.title.x = element_text(
      margin = margin(t = base_text_size),
      size = base_text_size * 0.75, face = "italic"
    ),
    axis.title.y = element_text(
      angle = 270,
      margin = margin(
        l = base_text_size,
        t = base_text_size
      ),
      size = base_text_size * 0.75, face = "italic"
    )
  )

plot_main
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_precip_for_margin-1.webp" alt="Map of mean annual precipitation in Spain prepared for adding marginal profiles. Colors distinguish the wetter north from the drier southeast." width="100%" />

### Profiling marginal plots

In the following code, I am drafting what the marginal plots would look like, so
we can have a preview of the final result:


``` r
# Profiling marginal plots

# Getting averages by x,y
marg_x <- precip_avg_mask |>
  as_tibble(xy = TRUE) |>
  drop_na() |>
  group_by(x) |>
  summarise(avg = mean(prec, na.rm = TRUE))

marg_y <- precip_avg_mask |>
  as_tibble(xy = TRUE) |>
  drop_na() |>
  group_by(y) |>
  summarise(avg = mean(prec, na.rm = TRUE))

# Cowplot would delete axis, we create an axis at 1000 and 2000
br_4marginal <- c(1000, 2000)

labs <- data.frame(labs = paste(
  prettyNum(br_4marginal, big.mark = " "),
  "mm."
))

labs$for_x <- max(marg_x$x) - diff(range(marg_x$x)) * 0.05
labs$for_y <- min(marg_y$y) + diff(range(marg_y$y)) * 0.05
labs$y <- br_4marginal

# Profiling
ggplot() +
  geom_col(
    data = marg_x,
    aes(x, avg, fill = avg),
    color = NA,
    show.legend = FALSE
  ) +
  geom_text(
    data = labs, aes(x = for_x, y = y, label = labs),
    nudge_y = 100,
    family = map_regular,
    size = 3
  ) +
  precip_scale +
  scale_y_continuous(
    breaks = br_4marginal,
    limits = c(0, max(br_4marginal) * 1.5)
  ) +
  theme_void() +
  theme(panel.grid.major.y = element_line(
    colour = "grey50",
    linetype = "dashed"
  ))
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_profile_marg-1.webp" alt="Bar profile of mean annual precipitation by east-west position in Spain. Bar height and color encode rainfall in millimeters, with the highest averages toward the west." width="100%" />

``` r

ggplot() +
  geom_col(
    data = marg_y,
    aes(y, avg, fill = avg),
    color = NA,
    show.legend = FALSE
  ) +
  geom_text(
    data = labs, aes(x = for_y, y = y, label = labs),
    nudge_y = 100,
    angle = 270,
    family = map_regular,
    size = 3
  ) +
  precip_scale +
  scale_y_continuous(
    breaks = br_4marginal,
    limits = c(0, max(br_4marginal) * 1.2)
  ) +
  coord_flip() +
  theme_void() +
  theme(panel.grid.major.x = element_line(
    colour = "grey50",
    linetype = "dashed"
  ))
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_profile_marg-2.webp" alt="Horizontal bar profile of mean annual precipitation by north-south position in Spain. Bar length and color encode rainfall in millimeters, with higher averages in the north." width="100%" />

### Putting all the pieces together

Finally, we use `cowplot::axis_canvas()` to create the marginal plots as we
want:


``` r
# Last step: We combine plots

# Marginal plots
plot_x <- axis_canvas(plot_main, axis = "x") +
  geom_col(
    data = marg_x,
    aes(x, avg, fill = avg),
    color = NA,
    show.legend = FALSE
  ) +
  geom_text(
    data = labs, aes(x = for_x, y = y, label = labs),
    # Adjust the position of the labels
    nudge_y = 300,
    family = map_regular,
    colour = ink,
    size = base_text_size * 0.72 / .pt
  ) +
  precip_scale +
  scale_y_continuous(
    breaks = br_4marginal,
    limits = c(0, max(br_4marginal) * 1.5)
  ) +
  theme_void() +
  theme(panel.grid.major.y = element_line(
    colour = "grey50",
    linetype = "dashed",
    linewidth = 0.1
  ))

plot_x
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_prepare_axis-1.webp" alt="Bar profile of mean annual precipitation from west to east in Spain, formatted for placement above the map. Height and color encode rainfall in millimeters." width="100%" />

``` r

plot_y <- axis_canvas(plot_main, axis = "y", coord_flip = TRUE) +
  geom_col(
    data = marg_y,
    aes(y, avg, fill = avg),
    color = NA,
    show.legend = FALSE
  ) +
  geom_text(
    data = labs, aes(x = for_y, y = y, label = labs),
    # Adjust the position of the labels
    nudge_y = 300,
    angle = 270,
    family = map_regular,
    colour = ink,
    size = base_text_size * 0.72 / .pt
  ) +
  precip_scale +
  scale_y_continuous(
    breaks = br_4marginal,
    limits = c(0, max(br_4marginal) * 1.5)
  ) +
  coord_flip() +
  theme_void() +
  theme(panel.grid.major.x = element_line(
    colour = "grey50",
    linetype = "dashed",
    linewidth = 0.1
  ))
plot_y
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_prepare_axis-2.webp" alt="Horizontal bar profile of mean annual precipitation from south to north in Spain, formatted for placement beside the map. Length and color encode rainfall in millimeters." width="100%" />

And insert everything in the main plot. See the final result:


``` r
# Combine all plots into one
sizes_axis <- grid::unit(.3, "null")

plot_main_final <- plot_main +
  theme(
    axis.title = element_text(colour = "grey30"),
    axis.text = element_text(colour = "grey30", face = "plain"),
    legend.title = element_text(size = base_text_size * 0.82),
    legend.text = element_text(size = base_text_size * 0.82, colour = ink)
  )

plot_final <- insert_xaxis_grob(plot_main_final, plot_x,
  position = "top",
  height = sizes_axis
)
plot_final <- insert_yaxis_grob(plot_final, plot_y,
  position = "right",
  width = sizes_axis * 1.25
)

gg_final <- ggdraw(plot_final)
gg_final
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_finalplot-1.webp" alt="Map of mean annual precipitation in Spain with hillshade and marginal bar profiles above and to the right. Colors encode rainfall; the profiles summarize east-west and north-south averages." width="100%" />

And with a bit of effort we got it.

## Recap

Much of the code we have created relates to the theming and labels of the plot.
Here you can find a simplified version:

<details markdown="1">

<summary>Simplified version</summary>


``` r
# Libraries
# Data manipulation
library(terra)
library(tidyterra)
library(dplyr)

# Get the data
library(geodata)

# Plotting
library(ggplot2)
library(scales)
library(cowplot)
library(colorspace)

# Get the data
mydir <- "~/R/mapslib/misc"

r <- elevation_30s("ESP", path = mydir) |>
  rename(alt = 1) |>
  mutate(alt = pmax(0, alt))

# Creating hillshade

slope <- terrain(r, "slope", unit = "radians")
aspect <- terrain(r, "aspect", unit = "radians")
hill <- shade(slope, aspect, 30, 45)

# normalize names
names(hill) <- "shades"

# Hillshading palette
pal_greys <- hcl.colors(1000, "Grays")

# Index of color by cell
index <- hill |>
  mutate(index_col = rescale(shades, to = c(1, length(pal_greys)))) |>
  mutate(index_col = round(index_col)) |>
  pull(index_col)

# Get cols
vector_cols <- pal_greys[index]

# Base hill plot
hill_plot <- ggplot() +
  geom_spatraster(
    data = hill, fill = vector_cols, maxcell = Inf,
    alpha = 1
  ) +
  theme_minimal(base_family = map_regular)

# Blend a thematic raster with the fixed hillshade colors
blend_hillshade <- function(data, fill_scale) {
  stopifnot(compareGeom(data, hill))
  thematic_plot <- ggplot() +
    geom_spatraster(data = data, maxcell = Inf) +
    fill_scale
  thematic_fill <- ggplot_build(thematic_plot)$data[[1]]$fill
  stopifnot(
    length(thematic_fill) == ncell(data),
    length(vector_cols) == ncell(hill)
  )

  # The layer underneath supplies the scale and legend
  thematic_plot +
    (list(
      geom_spatraster(data = data, fill = thematic_fill, maxcell = Inf),
      geom_spatraster(
        data = hill, fill = vector_cols, maxcell = Inf
      )
    ) |>
      ggblend::blend("multiply"))
}

# Overlay
precip <- geodata::worldclim_country("ESP", "prec", mydir)
precip_end <- sum(precip) |>
  project(hill) |>
  crop(hill) |>
  mask(hill) |>
  rename(prec = 1)

p_range <- as.vector(minmax(precip_end))

mypal <- sequential_hcl(
  n = 16,
  h = c(320, 80),
  c = c(60, 65, 20),
  l = c(30, 95), power = c(0.7, 1.3),
  rev = TRUE
)

precip_scale <- scale_fill_gradientn(
  colours = mypal, na.value = NA,
  limits = p_range
)
base_plot <- blend_hillshade(precip_end, precip_scale) +
  theme_minimal(base_family = map_regular) +
  theme(plot.background = element_rect(fill = "#F0FFFF"))

# Marginal plots
# Data
marg_x <- precip_end |>
  as_tibble(xy = TRUE) |>
  drop_na() |>
  group_by(x) |>
  summarise(avg = mean(prec, na.rm = TRUE))

marg_y <- precip_end |>
  as_tibble(xy = TRUE) |>
  drop_na() |>
  group_by(y) |>
  summarise(avg = mean(prec, na.rm = TRUE))

# Adding marginal plots

plot_x <- axis_canvas(base_plot, axis = "x") +
  geom_col(
    data = marg_x,
    aes(x, avg, fill = avg),
    color = NA,
    show.legend = FALSE
  ) +
  precip_scale +
  theme_void()

plot_y <- axis_canvas(base_plot, axis = "y", coord_flip = TRUE) +
  geom_col(
    data = marg_y,
    aes(y, avg, fill = avg),
    color = NA,
    show.legend = FALSE
  ) +
  precip_scale +
  theme_void() +
  coord_flip()

# All pieces together
sizes_axis <- grid::unit(.3, "null")

plot_final_simp <- insert_xaxis_grob(base_plot, plot_x,
  position = "top",
  height = sizes_axis
)
plot_final_simp <- insert_yaxis_grob(plot_final_simp, plot_y,
  position = "right",
  width = sizes_axis * 1.25
)

gg_final_simp <- ggdraw(plot_final_simp)
gg_final_simp
```

<img src="https://dieghernan.github.io/assets/img/blog/20221212_simplified-1.webp" alt="Simplified precipitation map of Spain with marginal bar profiles above and to the right. Colors encode rainfall, with higher averages in the north and west." width="100%" />

</details>

## References

- Fick, S. E., & Hijmans, R. J. (2017). WorldClim 2: New 1-km spatial resolution
  climate surfaces for global land areas. *International Journal of Climatology,
  37*(12), 4302–4315. <https://doi.org/10.1002/joc.5086>
- Harris, B. (2026, January 27). My ggplot2 blending adventure. *Reproducible
  Ruins*. <https://barney.fly.dev/2026/01/27/ggplot2-blending-adventure/>
- Royé, D. (2022, July 20). Hillshade effects. *Dr Dominic Royé*.
  <https://dominicroye.github.io/blog/hillshade-effect/>
