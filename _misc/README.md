# Miscellaneous

Working material that is not part of the blog. **Jekyll** does not publish this
folder. To run a script, open the project in **RStudio** and select **Source**.
The working directory must be the repository root.

| Path | Contents |
| --- | --- |
| [experiments/](experiments/) | Cartographic experiments and their maps. See their [guide](experiments/README.md). |
| [devto/](devto/) | Copies of posts and projects for DEV, written by `_Rmd/R/render_devto.R`. |
| [maintenance/](maintenance/) | Audits of links and references that the style guide cites. |
| [scripts/](scripts/) | One-off **R** scripts for maps and project images. |
| [branding/](branding/) | The logo, the script that makes it and the site icons, and the prompt of the chatbot header. |
| [config_build.yml](config_build.yml) | Settings for full builds in CI and Netlify. |

## Logo and icons

`branding/logo.R` draws the logo and makes `favicon.ico`, at the root, and every
icon in `assets/img/favicons/`:

1. To make the icons from `logo.png` and `logo.svg`, open the script and select
   **Source**.
2. To redraw both files from Eurostat data, run `draw_logo()` in the console
   and then `make_icons()`. Later data can change the map.

The avatar is a separate image that the script leaves alone.
