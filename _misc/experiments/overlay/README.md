# Elevation over RGB relief

Compare three representations of SRTM elevation blended with an Esri RGB
shaded-relief background using `ggblend::blend("multiply")`:

- Continuous elevation colors with a color bar.
- Binned elevation colors with a stepped legend.
- Filled elevation contours with a discrete legend.

Each country has its own palette, limits and breaks:

| Country | Palette | Limits | Breaks |
| --- | --- | --- | --- |
| [Bolivia](bolivia/) | `etopo1_hypso` | 0–6,500 m | 500 m |
| [Pakistan](pakistan/) | `pakistan` | 0–8,000 m | 500 m |
| [Spain](spain/) | `dem_poster` | 0–3,500 m | 250 m |
| [The United Kingdom](uk/) | `dem_print` | 0–1,400 m | 100 m |

The continuous and binned scales share explicit palette stops. The contour
version samples a discrete palette, so its colors need not match those of the
other two versions exactly.

## Run

Open the project in **RStudio**, choose the countries in `selected` at the top
of `overlay.R` and select **Source**. From a terminal at the repository root,
pass the names of the countries instead. Without names, it draws all of them:

```sh
Rscript _misc/experiments/overlay/overlay.R bolivia uk
```

To add a country, add a line to `countries`.

R dependencies: **terra**, **tidyterra**, **ggplot2**, **geodata**,
**maptiles**, **sf**,
**scales**, **ggblend**, **ragg** and **magick**.

## Data and rendering

Elevation comes from `geodata::elevation_30s()`. The background is
`Esri.WorldShadedRelief` at zoom 7, downloaded with **maptiles**. Data are
cached
under `~/R/mapslib/misc`; tiles and reusable mosaics are stored in its
**maptiles** and `maptiles/mosaics` subdirectories. The first run requires
network
access. Edit `data_dir` in the script to use another cache location.

The tile download covers the elevation raster's bounding box. There is no
additional vector mask: the background remains visible outside the elevation
coverage. Elevation is projected onto the RGB grid, and `compareGeom()` checks
that the grids match.

The RGB layer supplies its own colors, leaving one `fill` scale for elevation.
The legend shows the unblended elevation palette; the background also affects
the map's final colors. All raster cells are plotted with `maxcell = Inf`, and
**ragg** renders the compositing groups.

## Outputs

Each country has a folder with:

- `<country>-overlay-continuous.webp`
- `<country>-overlay-binned.webp`
- `<country>-overlay-contours.webp`
- `<country>-overlay-comparison.webp`: the three maps side by side.
- `session-info.txt`: the R environment used for rendering.

Individual maps are 12 × 9 inches at 220 dpi. Each map is resized to a width of
1,200 pixels before the comparison image is
assembled.

![Continuous, binned and filled-contour elevation overlays of Bolivia](bolivia/bolivia-overlay-comparison.webp)

Based on the [tidyterra overlay example](https://dieghernan.github.io/tidyterra/dev/articles/faqs.html#overlay).
