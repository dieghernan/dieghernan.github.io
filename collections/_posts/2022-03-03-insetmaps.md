---
series:
  - id: inset-maps
    order: 2
title: >-
  Insets with <strong>ggplot2</strong> and <strong>tmap</strong> - and
  <strong>mapsf</strong>!
subtitle: "A map on a map"
excerpt: A common challenge when creating maps is how to include an inset map in
  your visualization. An inset map is a smaller map usually included in a corner
  that may provide additional context to the overall map, or may include map
  units that would not usually be represented properly.
last_modified_at: 2026-11-26
syndication:
  - https://www.r-bloggers.com/2022/03/insets-with-ggplot2-and-tmap-and-mapsf/
  - https://dev.to/dieghernan/insets-with-ggplot2-and-tmap-and-mapsf-1fo4
  - https://oneworldwithr.substack.com/p/202203_insetmaps
tags:
  - inset-maps
  - ggplot2
  - tmap
  - mapsf
  - maps
  - sf
  - mapSpain
  - rspatial
  - rstats
  - r-bloggers
header_image: https://dieghernan.github.io/assets/img/cards/20220303_inset-1.webp
header_image_alt: >-
  Map of Brazil highlighted in red, with a world inset locating Brazil in
  South America.
header_image_width: 1200
header_image_height: 920
image_small: https://dieghernan.github.io/assets/img/cards/series/20220303_inset-1.webp
output:
  md_document:
    variant: gfm
    preserve_yaml: true
description: >-
  Create inset maps in R with ggplot2, tmap and mapsf to show geographic
  context and outlying regions.
social_image_width: 1200
social_image_height: 920
social_image_type: image/webp
seo_title: "Inset maps with ggplot2, tmap and mapsf: One World"
social_title: "Inset maps with ggplot2, tmap and mapsf"
social_image_alt: >-
  Map of Brazil highlighted in red, with a world inset locating Brazil in
  South America.
---



*This post is dedicated to [Dominic Royé](https://dominicroye.github.io/), AKA
[@dr_xeo](https://twitter.com/dr_xeo)*

A common challenge when creating maps is how to include an inset map in your
visualization. An inset map is nothing more than a smaller map usually included
in a corner that may provide additional context to the overall map. It is also
useful for representing spatial units that may form part of a country but whose
geographical location would result in an imperfect visualization, or for
including small units that would otherwise not be shown on the map.

I have already covered this [using the base `plot()`
function](https://dieghernan.github.io/201911_QuickR/). Here I use **cowplot**
with **ggplot2** and **tmap** 3.x, then show how to add insets directly in
**tmap** 4.x and **mapsf**.

## Test case: Canary Islands as an inset

In this example, I create a map of Spain using **mapSpain** and an inset for the
Canary Islands.

The "true" map of Spain is:


``` r
library(mapSpain)
library(sf)
library(ggplot2)
library(dplyr)

background <- "#fcfcfb"
map_title <- "inter-tight"
map_regular <- "inter"
sysfonts::font_add_google("Inter Tight", family = map_title)
sysfonts::font_add_google("Inter", family = map_regular)
showtext::showtext_opts(dpi = knitr::opts_chunk$get("dpi"))
showtext::showtext_auto()

theme_set(
  theme_grey(paper = background, base_family = map_regular) +
    theme(
      plot.title = element_text(family = map_title, face = "bold"),
      legend.title = element_text(family = map_title, face = "bold"),
      strip.text = element_text(family = map_title, face = "bold"),
      plot.margin = margin(10, 10, 10, 10)
    )
)

regions <- esp_get_ccaa(moveCAN = FALSE)

ggplot(regions) +
  geom_sf() +
  labs(title = "Map of Spain and the Canary Islands")
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_truemap-1.webp" alt="Map of Spain with autonomous community boundaries and the Canary Islands in their geographic position southwest of the mainland." width="100%" />

I use a different CRS for each part of Spain. In the case of mainland Spain, I
use ETRS89 / UTM 30N ([EPSG:25830](https://epsg.io/25830)) and for the Canary
Islands I use REGCAN95 / UTM 28N ([EPSG:4083](https://epsg.io/4083)).


``` r
main <- regions %>%
  filter(ccaa.shortname.es != "Canarias") %>%
  st_transform(25830)

ggplot(main) +
  geom_sf() +
  labs(
    title = "Map of mainland Spain",
    subtitle = "Including the Balearic Islands"
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_mainsub-1.webp" alt="Map of mainland Spain and the Balearic Islands with autonomous community boundaries, excluding the Canary Islands." width="100%" />

``` r


island <- regions %>%
  filter(ccaa.shortname.es == "Canarias") %>%
  st_transform(4083)

ggplot(island) +
  geom_sf() +
  labs(title = "Map of the Canary Islands (Spain)")
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_mainsub-2.webp" alt="Map of the Canary Islands in their local projected coordinate system." width="100%" />

So that was easy! Just a couple of maps using **ggplot2**. Let's start mixing
and matching!

## **ggplot2**

We have already created two quick maps with **ggplot2**. Now, to produce our map
with insets we will:

1.  Produce two plots: the main plot and the subplot, providing a minimal style.
    We will store them as `ggplot` objects.
2.  Combine both objects with **cowplot**.


``` r
# Main plot
main_gg <- ggplot(main) +
  geom_sf() +
  theme(
    plot.background = element_rect(fill = background),
    panel.background = element_blank(),
    panel.grid = element_blank(),
    axis.line = element_blank(),
    axis.ticks = element_blank(),
    axis.text = element_blank(),
    # Add a bit of margin on the bottom left
    # We will place the inset there
    plot.margin = margin(l = 80, b = 50, t = 10, r = 10)
  )

# Sub plot
sub_gg <- ggplot(island) +
  geom_sf() +
  # Add a border to the inset
  theme(
    panel.border = element_rect(fill = NA, colour = "black"),
    plot.background = element_blank(),
    panel.background = element_blank(),
    panel.grid = element_blank(),
    axis.line = element_blank(),
    axis.ticks = element_blank(),
    axis.text = element_blank(),
  )
```

We have our objects in place, and now is when the magic happens! With
**cowplot**, we can combine both maps into a single one. You may need to play a
bit with the parameters `x`, `y`, `hjust` and `vjust` of the subplot to improve
the placement:


``` r
library(cowplot)

# Use the same font metrics when arranging plots off screen.
cowplot::set_null_device(function(width, height) {
  cowplot::agg_null_device(width, height)
  grid::grid.newpage()
})

ggdraw() +
  draw_plot(main_gg) +
  draw_plot_label("Inset map with ggplot2 and cowplot",
    family = map_title, fontface = "bold",
    x = 0,
    hjust = 0
  ) +
  draw_plot(sub_gg,
    height = 0.2,
    x = -0.25,
    y = 0
  ) +
  theme(
    plot.background = element_rect(fill = background),
    plot.margin = margin(10, 10, 10, 10)
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_insetggplot-1.webp" alt="Map of Spain with the Canary Islands moved into a boxed inset at the lower left." width="100%" />

Note also that this approach is valid not only for maps, but for all types of
plots produced by **ggplot2**, since this package is not specific to map
objects:


``` r
# Combining non-spatial plots
library(palmerpenguins)

mass_flipper <- ggplot(
  data = penguins,
  aes(
    x = flipper_length_mm,
    y = body_mass_g
  )
) +
  geom_point(
    aes(
      color = species,
      shape = species
    ),
    size = 3,
    alpha = 0.8
  ) +
  theme_minimal(base_family = map_regular, paper = background) +
  theme(
    legend.title = element_text(family = map_title, face = "bold"),
    # Extra space on top for the title
    plot.margin = margin(t = 50, b = 10, l = 10, r = 10)
  ) +
  scale_color_manual(values = c("darkorange", "purple", "cyan4"))

flipper_hist <- ggplot(data = penguins, aes(x = flipper_length_mm)) +
  geom_histogram(aes(fill = species),
    alpha = 0.5,
    position = "identity",
    show.legend = FALSE
  ) +
  scale_fill_manual(values = c("darkorange", "purple", "cyan4")) +
  theme_void(base_family = map_regular) +
  theme(plot.background = element_blank())


# Nonsense plot!
ggdraw() +
  draw_plot(mass_flipper) +
  draw_plot_label("Example: Inset plot with ggplot2 and cowplot",
    family = map_title, fontface = "bold",
    x = 0,
    hjust = 0
  ) +
  draw_plot(flipper_hist,
    scale = 0.25,
    y = 0.2,
    x = -0.2
  ) +
  theme(
    plot.background = element_rect(fill = background),
    plot.margin = margin(10, 10, 10, 10),
    plot.title = element_text(margin = margin(10, 10, 20, 10))
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_insetggplot_nonsense-1.webp" alt="Scatter plot of penguin body mass against flipper length, colored by species, with an inset histogram of flipper length at the upper left." width="100%" />

## **tmap** 3.x

<div role="note" aria-label="Note" class="callout-note" markdown="1">

**Update (25 November 2026)**

**tmap** 4.x now includes native support for inset maps via
[`tm_inset()`](https://r-tmap.github.io/tmap/reference/tm_inset.html) and
[`tm_minimap()`](https://r-tmap.github.io/tmap/reference/tm_minimap.html). See
also the [vignette on inset maps and
minimaps](https://r-tmap.github.io/tmap/articles/adv_inset_maps).

For new work, see the [**tmap** 4.x example](https://dieghernan.github.io/202203_insetmaps/#update-tmap-4x).

</div>

In **tmap** 3.x, `tmap_grob()` converts each map into a graphical object that
**cowplot** can combine with the other map.


``` r
library(tmap)

main_tmap <- tm_shape(main) +
  tm_polygons() +
  tm_layout(
    inner.margins = c(.1, .2, 0, 0),
    frame = FALSE,
    bg.color = background,
    text.fontfamily = map_regular
  )

main_tmap <- tmap_grob(main_tmap)

sub_tmap <- tm_shape(island) +
  tm_polygons() +
  tm_layout(
    bg.color = background, text.fontfamily = map_regular,
    inner.margins = 0.1
  )

sub_tmap <- tmap_grob(sub_tmap)
```



Once we have these new "grobs", we can use the same approach as the one we
applied to **ggplot2** objects.


``` r
ggdraw() +
  draw_plot(main_tmap) +
  draw_plot_label("Inset map with tmap and cowplot",
    family = map_title, fontface = "bold",
    x = 0,
    hjust = 0
  ) +
  draw_plot(sub_tmap,
    height = 0.4,
    x = -0.3,
    y = -0.1
  ) +
  # And we can theme it with ggplot2!
  theme(
    plot.background = element_rect(fill = background),
    plot.margin = margin(10, 10, 10, 10)
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_insettmap-1.webp" alt="Map of Spain with regional boundaries and a Canary Islands inset at the lower left." width="100%" />

### Update: **tmap** 4.x {#update-tmap-4x}

On **tmap** 4.x use `tm_inset()`:


``` r
sub_tmap_4 <- tm_shape(island) +
  tm_polygons() +
  tm_layout(
    bg.color = background,
    frame = FALSE
  )

tm_shape(main) +
  tm_polygons() +
  tm_layout(
    inner.margins = c(.15, .3, 0, 0),
    frame = FALSE,
    bg.color = background,
    outer.bg.color = background,
    text.fontfamily = map_title,
    text.fontface = "bold"
  ) +
  tm_inset(sub_tmap_4,
    position = c("left", "bottom"), width = 13, height = 7,
    bg.color = background
  ) +
  tm_title("Inset map with tmap 4.x",
    size = 1.65, fontfamily = map_title, fontface = "bold"
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_insettmap_4-1.webp" alt="Map of Spain with regional boundaries and a Canary Islands inset at the lower left using tmap 4.x." width="100%" />

## Update: **mapsf**

[Timothée Giraud](https://rgeomatic.hypotheses.org/) (AKA
[@rgeomatic](https://twitter.com/rgeomatic)), the developer of **mapsf**, also
shared how to create inset maps using that package:


``` r
library(mapsf)

local({
  withr::local_options(list(mapsf.background = background))
  withr::local_par(list(bg = background, family = map_regular))

  mf_map(main)
  mf_layout("Inset map with mapsf",
    credits = "", scale = FALSE,
    arrow = FALSE, frame = FALSE
  )
  mf_inset_on(island, pos = "bottomright", cex = .3)
  mf_map(island)
  box(lwd = .5)
  mf_inset_off()
})
```

<img src="https://dieghernan.github.io/assets/img/blog/20220303_insetmapsf-1.webp" alt="Map of Spain with regional boundaries and a boxed Canary Islands inset at the lower right." width="100%" />


