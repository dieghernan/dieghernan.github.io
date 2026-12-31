# Publication conventions and examples

## Tags and metadata

Inspect comparable files before assigning tags. Current vocabulary includes
`rstats`, `rspatial`, `maps`, `beautiful-maps`, `r-bloggers`, `r-package`,
`dataset` and exact package names such as `sf`, `giscoR`, `ggplot2` and `terra`.
Projects use `project`, with technology/content tags and `discontinued` when
appropriate. Not every R post is a package announcement or a beautiful-map
post. The `r-bloggers` tag does not prove that an external copy exists.

Add actual external article URLs to `syndication`, in both Rmd and Markdown.
Use the existing “Also published on” mechanism rather than introducing a
second competing list. Never add the service homepage as a syndicated copy.
Project summaries and their structured data must agree with the original
project website, which is the source of truth. Do not copy its full catalog
into the blog or modify JSON-LD templates during a style-only task.

## Chulapa callouts and captions

Wrap the message in a [Chulapa 2 callout](https://dieghernan.github.io/chulapa2/docs/rich-content#callouts):

```markdown
<div role="note" aria-label="Warning" class="callout-warning" markdown="1">
These are estimated areas. Use official postal boundaries when available.
</div>
```

Use `callout-note` for context and updates, `callout-tip` for practical advice,
`callout-important` for significant notices such as discontinued projects,
`callout-warning` for limitations and `callout-caution` for serious warnings.
Match the accessible label to the theme's title. Chulapa supplies the title and
icon. Keep the markup synchronized between Rmd and Markdown.

An author's own figure in a post uses alt text without a visible caption:

```markdown
![Five generating sites and their Voronoi cells.](https://dieghernan.github.io/assets/img/blog/example.webp)
```

The URL illustrates the shape only. Use an actual existing/generated asset.
Figures produced by others may include an optional caption for credit or
context. Use the existing Kramdown `.caption` or HTML caption markup and keep
the alt text descriptive. Source attribution can also appear in the surrounding
prose or references. Project pages still require alt text and descriptive
captions, using their current markup.

## Reference style

Use APA 7 for each reference and alphabetize by the first author's surname
or by the group author. Keep Markdown bullets with continuation indentation
and preserve inline links in the article. Use the APA template for each
source type: journal articles, blog posts, reports, books, datasets or software.
Use sentence case where APA calls for it and preserve official names, accents,
citation anchors and the version actually used.

Match existing entries by DOI or canonical URL across posts, projects and
drafts. Reuse the same bibliographic text for the same work and version, and
keep corresponding Rmd and Markdown reference sections identical. Keep
documented exceptions, including the requested wording for Goerlich's
working paper. Consult `_misc/maintenance/references-audit.md` for legacy decisions.

Confirm metadata with publishers and repositories. Cross-check DOI and
bibliographic fields through Crossref, DataCite and OpenAlex as appropriate.
Check DOI resolution directly when a registry has no record. Use verified
ISSNs and ISBNs to disambiguate publications and editions. APA entries omit
these identifiers unless the source type requires them.

Prefer a DOI to a duplicate landing-page URL. Use absolute DOI resolver
links and omit terminal punctuation after URLs. Use `[DOI](https://doi.org/...)`
for long CRAN DOIs that could overflow on mobile. Use a short descriptive
link for similarly long non-DOI URLs. Keep supplemental links when they
point to a distinct updated version or documentation.

See [APA 7 reference examples](https://apastyle.apa.org/style-grammar-guidelines/references/examples).

## YAML chunk headers with knitr

The function is `knitr::convert_chunk_header()`, not `chunk_headers()`.
It moves inline fence options into the chunk body. Specify `type = "yaml"`
explicitly: the Rmd default is `"multiline"`, which uses R-style assignments
rather than YAML. The installed **knitr** 1.52 implementation was inspected and
its YAML conversion tested on 2026-11-05 without running the example chunks.

Required format:

````markdown
```{r}
#| label: voronoi-toy-example
#| echo: true
#| fig-width: 9
#| fig-height: 5
#| fig-alt: >-
#|   Five generating sites and their cells, including a bounded central cell.
#| fig-cap: ""

# Executable R code follows the YAML options.
```
````

Safe conversion of an authorized target, producing a temporary preview first:

```r
input <- "_Rmd/selected-post.Rmd"
converted <- tempfile(fileext = ".Rmd")
knitr::convert_chunk_header(input, output = converted, type = "yaml")
```

`output = NULL` returns the converted text. `output = identity` overwrites the
input and should be used only when that file's conversion is in scope. The
function does not knit or execute analysis code. It does not by itself add
missing labels or alt text, and leaves existing in-body option blocks
alone when no inline header parameters exist. Inspect those separately.

The implementation converts dotted option names to dashes and uses YAML
booleans such as `false`. Replace a literal `!expr c(...)` in `fig-alt` with
a YAML list in figure order. Use a folded scalar for a single description.
Preserve expressions that genuinely need R evaluation. The `width` argument
applies to the other conversion modes.

```yaml
#| fig-alt:
#|   - Elevation map before orientation correction.
#|   - Elevation map after reversing rows and columns.
```

Compare executable code before and after, using static extraction if useful:

```r
before <- knitr::purl(input, output = tempfile(), documentation = 0, quiet = TRUE)
after <- knitr::purl(converted, output = tempfile(), documentation = 0, quiet = TRUE)
stopifnot(identical(readLines(before), readLines(after)))
```

Also inspect labels, option values, multiline alt text, chunk references and
YAML boundaries. Static extraction alone does not prove option equivalence.
For new labels, use English descriptions rather than automatic `unnamed-chunk`
labels. Keep legacy labels where renaming could break figure URLs or references
unless the user authorizes that update.

Primary documentation:

- [knitr manual: convert_chunk_header](https://yihui.r-universe.dev/knitr/doc/manual.html).
- [knitr chunk options](https://yihui.org/knitr/options/).

## Render integration

Inspect `_Rmd/R/renderblog_v2.R` and the scripts that call it before
changing a rendering workflow. Sources are in `_Rmd/`, or `_Rmd/drafts/` for
drafts, article outputs in `collections/_posts/` or `collections/_drafts/` and
images in `assets/img/blog/` or `assets/img/drafts/` respectively.

Use `_Rmd/R/recreate_all.R` for selected published posts and
`_Rmd/R/recreate_drafts.R` for drafts. The user works in **RStudio**: name the
files in the list of each script and run it with **Source**. From a terminal,
pass the Rmd filenames from the repository root. The hidden `setup` chunk for an
ordinary published post uses the following defaults.

```r
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  warning = FALSE,
  message = FALSE,
  error = FALSE,
  dpi = 300,
  dev = "ragg_png",
  fig.cap = "",
  tidy = "styler",
  out.width = "100%"
)
```

Use 200 dpi for drafts with the existing draft renderer. Keep the figure
prefixes that the drafts use. In published posts with dated chunk labels,
`fig.path = "assets/img/blog/"` preserves the public filenames. Keep custom
prefixes, per-chunk dimensions and crop settings where the article uses them.
`out.width` controls the display width in the article.

Use the existing WebP conversion. Crop expendable outer whitespace with
`fig.crop = TRUE`. Keep the full canvas with `#| fig-crop: false` when a base
plot, inset or poster relies on that space. For cropped maps with a neutral
palette, a tinted background such as `#FEFDFD` prevents the PNG from becoming
grayscale, which the WebP writer cannot accept directly. Preserve diagnostic
PNGs the user deliberately keeps. After conversion, verify that
`header_image_width` and `header_image_height` match the final cover in pixels.
Measure the social image separately when it differs. Keep both sets of
dimensions in sync across the Rmd and Markdown. See the
[light image workflow](../../../../_Rmd/README.md#light-images) for updates
without rendering and for externally hosted covers.

### Map style references

- [tidyterra](../../../../_Rmd/2022-05-25-tidyterra.Rmd) shows shared typography
  and paper color across **ggplot2** and base graphics. Its `with_map_style()`
  restores `par()` after drawing.
- [Bertín](../../../../_Rmd/2023-12-16-bertin_dots.Rmd) shows the common
  **ggplot2** theme alongside a custom composition with rich-text labels.
- [Unknown Pleasures](../../../../_Rmd/2022-05-01-Unknown-pleasures-R.Rmd) is
  the reference for opting out of cropping in individual `terra::plot()`
  chunks and retaining the separate dark poster design.
