---
title: "Introducing <strong>geobounds</strong>"
subtitle: "Easy access to administrative boundaries from geoBoundaries"
description: >-
  Retrieve administrative boundaries as ready-to-use sf objects in R with
  geobounds, including simplified and harmonized datasets.
excerpt: >-
  Retrieve administrative boundaries as ready-to-use sf objects in R with
  geobounds.
syndication:
  - https://www.r-bloggers.com/2026/02/introducing-geoboundaries/
  - https://dev.to/dieghernan/introducing-geobounds-3gi0
  - https://oneworldwithr.substack.com/p/202602_geobounds
tags:
  - geobounds
  - r-package
  - dataset
  - maps
  - ggplot2
  - sf
  - rspatial
  - rstats
  - r-bloggers
last_modified_at: 2026-11-14
output:
  html_document:
  md_document:
    variant: gfm
    preserve_yaml: true
header_image: https://dieghernan.github.io/assets/img/cards/202602-overlaps-1.webp
header_image_alt: >-
  Map of India and Pakistan with translucent country fills. Overlapping
  boundaries in Kashmir reveal conflicting territorial claims.
header_image_width: 1200
header_image_height: 1009
schema_image:
  - https://dieghernan.github.io/assets/img/blog/202602-overlaps-1.webp
  - https://dieghernan.github.io/assets/img/blog/202602-all-levs-1.webp
  - https://dieghernan.github.io/assets/img/blog/202602-simpl-1.webp
social_image_width: 1200
social_image_height: 1009
social_image_type: image/webp
social_image_alt: >-
  Map of India and Pakistan with translucent country fills. Overlapping
  boundaries in Kashmir reveal conflicting territorial claims.
---



If you've ever worked with spatial data in **R**, this may ring a bell...

- Search for boundary data
- Figure out which version is "official"
- Download a shapefile
- Unzip it
- Load it
- Fix projections
- Repeat

While searching for new data sources, I found the excellent
[geoBoundaries](https://www.geoboundaries.org/) database. However, accessing the
data can be tedious because it comes in zipped shapefiles. As any GIS
professional knows, [shapefiles should die!](http://switchfromshapefile.org/)

Previously, the **rgeoboundaries** package was on CRAN and allowed access to the
geoBoundaries API, but it was archived. So I decided to create my own version,
and **geobounds** was born.

- Source code: <https://github.com/dieghernan/geobounds>
- **pkgdown** website: <https://dieghernan.github.io/geobounds/>

**geobounds** connects directly to geoBoundaries and returns clean, ready-to-use
**sf** objects with a single function call. No manual downloads and no shapefile
handling.

This is how it works.

## Installation

Install **geobounds** from [CRAN](https://cran.r-project.org/package=geobounds):


``` r
install.packages("geobounds")
```

Load **geobounds** and the packages used in the examples:


``` r
library(geobounds)
library(sf)
library(ggplot2)
library(dplyr)

# Define a common theme for the maps.
background <- "#F5F5F5"

map_title <- "inter-tight"
map_regular <- "inter"

sysfonts::font_add_google("Inter Tight", family = map_title)
sysfonts::font_add_google("Inter", family = map_regular)
showtext::showtext_opts(dpi = knitr::opts_chunk$get("dpi"))
showtext::showtext_auto()

theme_set(
  theme_grey(
    base_family = map_regular, paper = background,
    base_size = 8
  ) +
    theme(
      plot.title = element_text(family = map_title, face = "bold"),
      legend.title = element_text(family = map_title, face = "bold"),
      strip.text = element_text(family = map_title, face = "bold"),
      plot.margin = margin(10, 10, 10, 10)
    )
)
```

## Getting administrative levels (ADM)

Administrative level 0 (ADM0) corresponds to countries:


``` r
# Panama

gb_get_adm0(country = "Panama") |>
  ggplot() +
  geom_sf(fill = "#072357") +
  labs(caption = "Source: www.geoboundaries.org")
```

<img src="https://dieghernan.github.io/assets/img/blog/202602-adm0-1.webp" alt="Map of Panama showing its national boundary and offshore islands." width="100%" />

You can also retrieve multiple administrative levels at once. For example:


``` r
# Simplified files
gb_get(country = "Panama", adm_lvl = "all", simplified = TRUE) |>
  ggplot() +
  geom_sf(aes(fill = shapeType), color = "grey50", linewidth = 0.1) +
  facet_wrap(vars(shapeType)) +
  scale_fill_viridis_d() +
  labs(
    title = "Administrative levels of Panama",
    fill = "level",
    caption = "Source: www.geoboundaries.org"
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/202602-all-levs-1.webp" alt="Four maps of Panama comparing national, provincial and finer administrative boundaries at levels ADM0 through ADM3." width="100%" />

## Composite Global Administrative Zones (CGAZ)

Individual country files can reflect different views of where borders lie. When
you combine them, you may see:

- Overlapping boundaries
- Geographic gaps
- Disputed territories

For clean global visualizations, geoBoundaries provides a Composite Global
Administrative Zones (CGAZ) dataset that can be accessed with `gb_get_world()`.

Here's an example with country-level files:


``` r
# Using individual (gb_get_adm) shapefiles
gb_get_adm0(country = c("India", "Pakistan")) |>
  # Disputed area: Kashmir
  ggplot() +
  geom_sf(aes(fill = shapeName), alpha = 0.5) +
  scale_fill_manual(values = c("#FF671F", "#00401A")) +
  labs(
    fill = "Country",
    title = "Map of India & Pakistan",
    subtitle = "Note the overlap in the Kashmir region",
    caption = "Source: www.geoboundaries.org"
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/202602-overlaps-1.webp" alt="Map of India and Pakistan with translucent country fills. Overlapping boundaries in Kashmir reveal conflicting territorial claims." width="100%" />

And here's the same comparison using CGAZ with `gb_get_world()`:


``` r
gb_get_world(c("India", "Pakistan")) |>
  ggplot() +
  geom_sf(aes(fill = shapeName), alpha = 0.5) +
  scale_fill_manual(values = c("#FF671F", "#00401A")) +
  labs(
    fill = "Country",
    title = "Map of India & Pakistan",
    subtitle = "CGAZ does not overlap",
    caption = "Source: www.geoboundaries.org"
  )
```

<img src="https://dieghernan.github.io/assets/img/blog/202602-cgaz-1.webp" alt="Map of India and Pakistan using harmonized boundaries. The country polygons meet without overlapping in Kashmir." width="100%" />

## Understanding the data

The geoBoundaries database undergoes rigorous quality assurance, including
manual review and hand-digitization of physical maps. This ensures the highest
level of spatial accuracy for scientific and academic research.

This precision comes at a cost: some files can be large and take longer to
download. For visualization and general mapping, we recommend using simplified
datasets by setting `simplified = TRUE`.


``` r
# Different resolutions
norway <- gb_get_adm0("NOR") |>
  mutate(res = "Full resolution")
print(object.size(norway), units = "Mb")
#> 26.5 Mb

norway_simp <- gb_get_adm0(country = "NOR", simplified = TRUE) |>
  mutate(res = "Simplified")
print(object.size(norway_simp), units = "Mb")
#> 1.5 Mb

norway_all <- bind_rows(norway, norway_simp)

# Plot with ggplot2
ggplot(norway_all) +
  geom_sf(fill = "#BA0C2F", color = "#00205B") +
  facet_wrap(vars(res)) +
  labs(caption = "Source: www.geoboundaries.org")
```

<img src="https://dieghernan.github.io/assets/img/blog/202602-simpl-1.webp" alt="Two maps of Norway comparing full-resolution and simplified national boundaries. Simplification retains the broad outline while reducing coastline detail." width="100%" />

## Caching

Downloaded files are cached locally. That means:

- You download once
- Re-running your script is fast
- Your workflow stays reproducible

You can set the cache directory with:


``` r
gb_set_cache_dir("a/path/to/a/folder")
```

## When should you use **geobounds**?

Use **geobounds** when:

- You need reliable global administrative boundaries
- You want reproducible workflows
- You prefer code over manual downloads
- You're creating maps or dashboards or conducting spatial analyses

## Related packages

**geobounds** is not alone in this space. Depending on your needs, you might
also want to look at:

### **rnaturalearth**

A very popular package to access Natural Earth datasets directly from **R**.
It's lightweight and great for quick global maps, especially at small scales.

If you need physical layers (rivers, coastlines, elevation) alongside political
boundaries, this is often a good choice.

### **giscoR**

If your focus is Europe, **giscoR** provides direct access to Eurostat GISCO
data. It's particularly useful for NUTS regions and European statistical
boundaries.

### **osmdata**

When administrative boundaries are not enough and you need OpenStreetMap
features (roads, POIs, land use, etc.), **osmdata** gives you powerful querying
capabilities.

## Bottom line

I built **geobounds** to provide direct access to geoBoundaries products. I hope
this package will help you in your GIS journey.

Happy mapping!
