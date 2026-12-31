# Write and publish a post

Posts with **R** code are written here as `.Rmd` files:

| Path                      | Contents                                          |
|---------------------------|---------------------------------------------------|
| `_Rmd/`                   | Sources of published posts, named with their date |
| [`_Rmd/drafts/`](drafts/) | Sources of drafts, without a date                 |
| [`_Rmd/R/`](R/)           | Scripts that render them                          |

The scripts render each one to Markdown in `collections/` and its figures to
WebP in `assets/img/`. Write new posts in the `.Rmd` and keep it in sync with
the generated Markdown. When reconciling editorial differences in a published
post, use the published Markdown as the source of truth. If rendering is out of
scope, synchronize safe editorial changes directly in both files.

## In short

1.  [Write](#1-write-the-draft) `_Rmd/drafts/my-post.Rmd`. Give each figure a
    label and a `fig-alt`, and use one of them as `header_image` and
    `social_image`.
2.  [Render the draft](#2-render-and-preview-it): name it in the list of
    `recreate_drafts.R` and select **Source**. Preview it with
    `bundle exec jekyll serve --drafts` in the **Terminal** tab.
3.  [Turn it into a post](#3-turn-it-into-a-post): move it out of `drafts/`, add
    the date to the name, change the image paths and render it with
    `recreate_all.R`.
4.  [Check it](#4-check-it) and [publish it](#5-publish-it) with every file that
    changed.

Rendering converts the figures to WebP, caps their width, makes the light copies
of the cover and updates the front matter. These chunk options change what it
does with a figure:

| Option                    | Use                                              |
|---------------------------|--------------------------------------------------|
| `#\| web_max_width: 1600` | Keep more detail than the usual 1200 px          |
| `#\| gallery: true`       | Show the figure in the gallery once it is a post |

For the details, see [Light images](#light-images).

## Before you start

Open `dieghernan.github.io.Rproj` in **RStudio**. The console and the
**Terminal** tab then start at the repository root, where every script and
command in this guide must run.

- **Render with Source, not Knit.** Open the script and select **Source**, or
  run `source()` in the console. **Knit** skips the scripts: it neither converts
  the figures nor writes the Markdown to `collections/`. Running single chunks
  while you write is fine.
- **Check the list first.** `recreate_drafts.R` and `recreate_all.R` render the
  files in the list at the top of each script. Leave only the ones you want
  uncommented and save the script.

Without **RStudio**, see [Render from a terminal](#render-from-a-terminal).

| Script in `R/`      | Use                                               |
|---------------------|---------------------------------------------------|
| `recreate_drafts.R` | Render drafts to `collections/_drafts/`           |
| `recreate_all.R`    | Render published posts to `collections/_posts/`   |
| `light_images.R`    | Make light copies of the header and social images |
| `render_devto.R`    | Convert posts and projects for DEV                |
| `renderblog_v2.R`   | Functions the other scripts share                 |

Rendering a post or draft refreshes its figure proportions in
`_data/article_image_ratios.yml`. Jekyll uses them to reserve space for local
figures until they download. To refresh the proportions from existing Markdown
without running the Rmd or rewriting images, run from the repository root:

``` r
source("_Rmd/R/article_image_ratios.R")
update_article_image_ratios("collections/_posts/2026-12-04-never-trust-a-map.md")
```

The renderer caps generated WebP figures at 1200 px wide, after cropping, and
keeps their proportions. This includes figures hidden with `fig-show: hide`. For
a map with fine detail, set a wider limit in its chunk with
`#| web_max_width: 1600`, or `Inf` to keep the full width. Existing images
linked from Markdown are outside this step.

Rendering stops if R does not use UTF-8, because characters such as `·` would
appear as `<U+00B7>` in the figures and the text. If that happens, unset
`LC_ALL`, `LC_CTYPE` and `LANG` and restart R.

## 1. Write the draft

1.  Create `_Rmd/drafts/my-post.Rmd`, without a date. Copy the front matter and
    the `setup` chunk from a recent draft or post, with `dpi = 200`. If the
    plots use **showtext**, set `showtext::showtext_opts()` to the same dpi, or
    their text comes out tiny.
2.  Point `header_image` and `social_image` to the figure for the cover, named
    after the file and the chunk:
    `https://dieghernan.github.io/assets/img/drafts/my-post-cover-1.webp`.
3.  Fill in `excerpt`, `description`, `tags` and `social_image_alt`. To join a
    series, add its `id` and `order`. The series are in `_config.yml`.

Use the [`site-editor` agent](../.github/agents/site-editor.agent.md) with the
[`site-style` skill](../.agents/skills/site-style/SKILL.md) when writing or
reviewing a post. The [editorial and publication
guide](../.agents/skills/site-style/references/publication.md) covers figure alt
text, chunk options and APA 7 references.

## 2. Render and preview it

1.  Open `_Rmd/R/recreate_drafts.R` and name the draft in its list:

    ``` r
    drafts <- c(
      "my-post.Rmd"
    )
    ```

2.  Save it and select **Source**, or run in the console:

    ``` r
    source("_Rmd/R/recreate_drafts.R")
    ```

3.  Start the preview server in the **Terminal** tab and open
    [localhost:4000](http://localhost:4000/):

    ``` sh
    bundle exec jekyll serve --drafts
    ```

    Leave it running. After each render, wait for **Jekyll** to rebuild the site
    and reload the page.

The render script formats the R code with **styler**, makes the light copy of
the cover and updates its dimensions. To format an Rmd on its own, use
`styler::style_file()`. GitHub Pages excludes drafts. Netlify builds include
them.

## 3. Turn it into a post

1.  In the **Files** pane, move `my-post.Rmd` from `_Rmd/drafts/` to `_Rmd/`
    with **More \> Move** and rename it with the publication date:
    `2027-01-15-my-post.Rmd`.

2.  In the `.Rmd`, with **Find/Replace**:

    - Set `dpi = 300`, also in `showtext_opts()` if it has its own value.
    - Change the image paths from `assets/img/drafts/my-post-` to
      `assets/img/blog/2027-01-15-my-post-`.
    - Add the `r-bloggers` tag if the post should reach R-bloggers.

3.  Open `_Rmd/R/recreate_all.R` and leave only the new post in its list. Any
    other uncommented post is rendered again:

    ``` r
    posts <- c(
      "2027-01-15-my-post.Rmd"
      # "2026-12-04-never-trust-a-map.Rmd"
    )
    ```

4.  Save it and select **Source**, or run in the console:

    ``` r
    source("_Rmd/R/recreate_all.R")
    ```

5.  Delete `collections/_drafts/my-post.md` and its figures in
    `assets/img/drafts/`. Remove the draft from the list in `recreate_drafts.R`.

## 4. Check it

- Read the post with `bundle exec jekyll serve`, on a narrow screen too, in
  light and dark mode.
- Check the figures, their alt text and the links.
- Check its card in the blog listing and, in a series, the series panel.
- Run the [repository checks](../README.md#checks).

## 5. Publish it

In the **Git** pane, stage the `.Rmd`, the Markdown, the new images in
`assets/img/blog/` and `assets/img/cards/`, the changed files in `_data/` and
the deleted draft. If you featured a figure, add `assets/img/feat/` and
`_pages/gallery.md`. Commit and push to `main`. GitHub Actions deploys the site,
updates the search index, notifies IndexNow and sends the Webmentions.

## 6. Share it

1.  For DEV, open `_Rmd/R/render_devto.R` and select **Source**. It converts
    every post and project, so commit only the new file in `_misc/devto/` and
    discard the other changes in the **Git** pane.
2.  As copies on R-bloggers, Substack or DEV go live, add their public
    permalinks under `syndication` in both the `.Rmd` and the Markdown, and push
    again.

## Light images

The header and the listing cards show copies of up to 1200 pixels from
`assets/img/cards/`. The article keeps the full figure. When `renderblog_v2.R`
converts a cover to WebP, it makes a copy if the image is wider than 1200 pixels
or larger than 60 kB, points the front matter to it and refreshes it on later
renders.

After conversion, the renderer measures the final local `header_image` and
writes `header_image_width` and `header_image_height` in pixels to both the
Rmd and Markdown files. Chulapa uses these values to reserve space while the
image loads. A separate social image can have different dimensions.

To refresh only the header dimensions without rendering or creating copies,
run this from the repository root. Include the matching Rmd when available.

``` r
source("_Rmd/R/light_images.R")
light_front_matter(c("index.md", "blog/index.html"), header_only = TRUE)
```

For images hosted outside this repository, measure the file served by the
exact URL and set both fields manually. The renderer leaves them unchanged.

Every post, but not a draft, also gets its cover cropped to 16:9 in
`assets/img/cards/series/`, which the Series page uses too. Commit it with the
other images. The renderer names that crop as `image_small` in the front matter
when it saves at least a quarter of the cover, so listings, the search and the
header on phones load it. Projects that show the cover as a large header photo
leave it out.

For a page without an `.Rmd`, such as a project, run in the console:

``` r
source("_Rmd/R/light_images.R")
light_front_matter("collections/_projects/my-project.md")
```

To feature a figure in the gallery, add `#| gallery: true` to its chunk.
Rendering the post, but not the draft, copies it to `assets/img/feat/`, writes
its `fig-alt` in `_pages/gallery.md` and makes the 800 px copy that the gallery
shows. To take it out, remove the option, both images, its text in
`_pages/gallery.md` and its line in `_data/gallery_previews.yml`.

Images on other sites need a manual step, described in the script's header.

## Render from a terminal

The scripts also take the files as arguments, which replace their lists for that
run:

``` sh
Rscript _Rmd/R/recreate_drafts.R my-post.Rmd
Rscript _Rmd/R/recreate_all.R 2027-01-15-my-post.Rmd
Rscript _Rmd/R/light_images.R collections/_projects/my-project.md
Rscript _Rmd/R/render_devto.R
```
