# Cartographic experiments

Standalone R scripts and their generated maps. In **RStudio**, open the project
and select **Source** in the script. The `Rscript` commands in each README do the
same from a terminal at the repository root. Each README describes the
dependencies, data cache and outputs.

| Experiment | Purpose |
| --- | --- |
| [Elevation over RGB relief](overlay/README.md) | Compare continuous, binned and filled-contour elevation over Esri relief in four countries. |
| [Multidirectional hillshade](multidirectional/README.md) | Compare single-direction and multidirectional RGB lighting inspired by Dominic Royé in five countries. |
| [Romania hillshade](romania-blend/README.md) | Compare transparency and multiply blending with calculated hillshade. |
| [Spain hillshade](spain-blend/README.md) | Compare transparency, continuous multiply and binned multiply. |
| [Switzerland GDAL blend](switzerland-gdal-blend/README.md) | Compare GDAL pixel blending with ggblend compositing. |
| [Switzerland hillshade](switzerland-hillshade/README.md) | Compare hillshades from terra, metR and map tiles. |
| [China RGB hillshade](china-rgb-hillshade/README.md) | Test one-band RGB hillshade with a normal elevation legend on a large raster. |
| [Waterman world map](waterman/README.md) | Render D3's polyhedral Waterman projection from R through V8. |
| [Local equal-area silhouettes](local-laea/README.md) | Compare five world projections against the same locally projected land shapes. |
| [Tissot's indicatrix](tissots.R) | Map the distortion of common world projections. Script only, with no saved maps. |
| [Hillshading guide](hillshading-guide/hillshading-guide.md) | Earlier version of the [current draft](../../_Rmd/drafts/better-hillshading-R.Rmd), with its [code](hillshading-guide/hillshading-code.R). |

The hillshade and RGB overlay scripts blend graphical layers through
**ggblend**.
The Swiss GDAL experiment also creates a reusable blended GeoTIFF with GDAL.
The RGB backgrounds already contain shading and color, so multiplying them by
an elevation palette affects both the hue and brightness of the result.

The maps are saved as lossy WebP at quality 90.

These are exploratory examples. Package versions, fonts and changes in remote
data can affect rerendered maps. The raster comparison scripts save their R
session information beside the images.
