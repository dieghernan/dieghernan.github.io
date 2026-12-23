# Multidirectional RGB hillshade

Compare four hillshade variants using the same SRTM elevation grid of each
country:

- The shared lighting baseline: altitude 30° and azimuth 270°.
- A single light: altitude 45° and azimuth 300°.
- Four lights: altitude 45° and azimuths 270°, 15°, 60° and 330°.
- The same four lights with a percentile-based contrast stretch.

The single-light and four-light setups follow Dominic Royé's
[Hillshade effects](https://dominicroye.github.io/blog/hillshade-effect/).
This adaptation averages the four normalized hillshades instead of summing
them, keeping the result within 0–255. The fourth variant stretches that same
average using the method from the [first hillshade post](https://dieghernan.github.io/202210_tidyterra-hillshade/).
It maps the 5th and 95th percentiles to 0 and 255 and clips values outside
that range. The last two panels use identical lighting, so their difference
shows the effect of the stretch.

Each hillshade is displayed as one band repeated across the RGB channels with
`geom_spatraster_rgb()`. Elevation supplies the only `fill` scale and its
legend. **ggblend** multiplies the layers with hillshade opacity of 85%.
The maps of a country share its palette and elevation limits, with no raster
interpolation:

| Country | Palette | Limits | Legend ticks |
| --- | --- | --- | --- |
| [Bolivia](bolivia/) | `etopo1_hypso` | 0–6,500 m | 1,000 m |
| [Pakistan](pakistan/) | `pakistan` | 0–8,000 m | 1,000 m |
| [Romania](romania/) | `dem_poster` | From the data | 500 m |
| [Spain](spain/) | `spain` | From the data | 500 m |
| [Switzerland](switzerland/) | `dem_poster` | From the data | 1,000 m |

No **ggnewscale** or external GDAL executable is required.

## Run

Open the project in **RStudio**, choose the countries in `selected` at the top
of `multidirectional.R` and select **Source**. From a terminal at the repository
root, pass the names of the countries instead. Without names, it draws all of
them:

```sh
Rscript _misc/experiments/multidirectional/multidirectional.R spain romania
```

To add a country, add a line to `countries`.

R dependencies: **terra**, **tidyterra**, **ggplot2**, **geodata**, **scales**,
**ggblend**, **ragg** and **magick**.

The script reuses the elevation cache in `~/R/mapslib/misc`. The first
run requires network access. Slope and aspect are calculated once at the
source resolution, without reprojection, as in the original hillshade
blending experiment.

## Outputs

Each country has a folder with:

- `<country>-baseline.webp`: the shared lighting baseline rendered as RGB.
- `<country>-single.webp`: Royé's single-direction lighting setup.
- `<country>-multi.webp`: the average of four directional hillshades.
- `<country>-multi_stretched.webp`: the four-direction average with stretched
  contrast.
- `<country>-comparison.webp`: all four maps side by side.
- `validation.txt`: numerical, grid and thematic scale checks.
- `session-info.txt`: the R environment used for rendering.

Individual maps are 8 × 6.5 inches at 180 dpi.

![Spain with baseline, single-direction and two multidirectional hillshades](spain/spain-comparison.webp)
